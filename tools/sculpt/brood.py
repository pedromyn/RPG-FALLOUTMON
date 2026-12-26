"""Sculpts Garredoma, the guardian of the Seed, into godot/showcase/garredoma.glb: a marsh bird on four legs that lives in the greenhouses.
A gardener's bell jar fell over its head when it was a chick, and it grew on inside it. It took the Seed for its egg, sat on it for years, and
the breast that kept it warm is hollow now and glows. The jars with seedlings that people left behind it carries on its back like a clutch.
Usage: python tools/sculpt/brood.py      (needs numpy, scipy, pillow and fast-simplification)
"""
from dwellers import *

LEAF = [.10, .55, .92, 1., .86, .58, .02]
def bent(o, d, l, drop, side=0.):
    """The line of a long leaf from o along d. drop: how far its end hangs, side: how far it swings out."""
    o, d = V(*o), V(*d) / np.linalg.norm(V(*d)); return [tuple(map(float, o + d * l * u + V(side * u * u, -drop * u * u, 0))) for u in (0, .3, .65, 1.)]
def blade(pts, w, side, k=4): return strand(pts, [w * a for a in LEAF], .10, side, k, 6)
def rib(pts, w, side): return strand(pts, [w * .13, w * .12, w * .09, w * .02], 1.15, side, 4, 5)

def garredoma():
    R = np.random.RandomState(21)
    # a heavy body, low at the breast. The place where the egg should be is hollow
    HB = V(0, 1.150, .400); egg = lambda p, g=0.: (lambda q: np.hypot(np.hypot(q[..., 0], q[..., 2] * .8), q[..., 1] * np.where(q[..., 1] > 0, .62, .86)) - .195 - g)(p - HB)
    body0 = lambda p: smin(smin(ell(p, (0, 1.260, -.060), (.450, .430, .560)), ell(p, (0, 1.200, .260), (.350, .400, .300)), .12), cap(p, (0, 1.330, -.450), (0, 1.300, -.860), .270, .110), .12)
    NK = [(0, 1.440, .340), (0, 1.720, .640), (0, 2.020, .700), (0, 2.300, .520), (0, 2.560, .500)]; NR = [.210, .135, .100, .088, .080]; neck0 = lambda p: rope(p, NK, NR, .03, 6)
    whole = lambda p: smax(smin(body0(p), neck0(p), .12), -egg(p), .045); hollow = lambda p: np.maximum(np.abs(egg(p, .004)) - .012, body0(p) + .012)
    glow_ = lambda p: (lambda a, y: np.maximum(np.abs(egg(p, .004)) - .024, np.abs(((a / (2 * np.pi) * 11 + .35 * np.sin(y * 17)) % 1) - .5) * .11 - .010 * np.clip(1.5 - (p[..., 2] - .22) * 4, 0, 1)))(np.arctan2(p[..., 0], p[..., 1] - 1.15), np.hypot(p[..., 0], p[..., 1] - 1.15)) + 9 * (body0(p) > -.012)
    heart_ = lambda p: ell(p, (0, 1.150, .300), (.085, .120, .080))
    def wt(v): y, z = v[..., 1], v[..., 2]; n = ss(1.52, 1.76, y) * ss(.10, .40, z); m = ss(1.98, 2.22, y) * n; return {"body": 1 - n, "neck": n - m, "neck_2": m}
    A = ((-.56, .70, -1.02), (.56, 2.66, .92))
    # four legs of a wader. The knees that bend backwards are its heels
    FL = [(.230, 1.060, .200), (.330, .640, .060), (.340, .090, .190)]; BL = [(.230, 1.060, -.380), (.360, .660, -.720), (.370, .090, -.580)]; legs_ = lambda p: np.minimum.reduce([smin(smin(cap(sx(p), l[0], l[1], .120, .040), cap(sx(p), l[1], l[2], .034, .030), .02), L(sx(p) - V(*l[1])) - .054, .03) for l in (FL, BL)])
    TO = [(-.62, .30), (-.05, .36), (.52, .30), (3.1, .17)]
    def toes(p): q = sx(p); return np.minimum.reduce([rope(q, [(l[2][0], .080, l[2][2]), (l[2][0] + np.sin(a) * r * .5, .060, l[2][2] + np.cos(a) * r * .5), (l[2][0] + np.sin(a) * r, .020, l[2][2] + np.cos(a) * r)], [.032, .024, .015], .012, 4) for l in (FL, BL) for a, r in TO])
    def claw_(p): q = sx(p); return np.minimum.reduce([cap(q, (l[2][0] + np.sin(a) * r, .024, l[2][2] + np.cos(a) * r), (l[2][0] + np.sin(a) * (r + .09), .004, l[2][2] + np.cos(a) * (r + .09)), .018, .002) for l in (FL, BL) for a, r in TO])
    scute = lambda p: np.maximum(legs_(p) - .008, np.abs((p[..., 1] / .052) % 1 - .5) * .052 - .017) + 9 * ((p[..., 1] > .60) | (p[..., 1] < .12))
    lw = lambda v: {f"limb_{i}": ((v[..., 0] > 0) == (i % 2 == 0)) * ((v[..., 2] > -.10) == (i < 2)) * 1. for i in range(4)}
    # the bell jar, and what looks out of it
    JC = V(0, 2.610, .520); prof = lambda y: np.interp(y, [-.14, .0, .16, .30, .40, .46, .49], [.345, .325, .318, .290, .215, .110, .0]).astype(np.float32); jq = lambda p: tilt(p, tuple(JC), .10, 0); jr = lambda q: np.hypot(q[..., 0], q[..., 2]); HOLE = V(0, -.010, .330)
    torn = lambda q: (lambda a, r: r - .105 - .050 * np.abs(((a / (2 * np.pi) * 9) % 1) - .5) * 2)(np.arctan2(q[..., 0], q[..., 1] + .010), np.hypot(q[..., 0], q[..., 1] + .010)) + 9 * (q[..., 2] < 0)
    def turned(prof_, n, keep=lambda c: np.ones(len(c), bool)):      # a wall of glass, turned on a lathe: one skin with even normals
        P_ = np.array(smooth([(0, y, r) for y, r in prof_], 7), np.float32); a = np.arange(n) * 2 * np.pi / n; v = np.stack([P_[:, None, 2] * np.sin(a), P_[:, None, 1] + 0 * a, P_[:, None, 2] * np.cos(a)], -1); g = np.gradient(P_, axis=0); m = np.stack([-g[:, None, 1] * -np.sin(a), -g[:, None, 2] + 0 * a, g[:, None, 1] * np.cos(a)], -1); m /= np.maximum(L(m), 1e-6)[..., None]
        F = np.array([t for i in range(len(P_) - 1) for j in range(n) for p, q in [(i * n + j, i * n + (j + 1) % n)] for t in ((p, q, q + n), (p, q + n, p + n))]); v = v.reshape(-1, 3); return v.astype(np.float32), m.reshape(-1, 3).astype(np.float32), F[keep(v[F].mean(1))]
    JP = [(-.14, .345), (.0, .328), (.16, .318), (.30, .285), (.40, .215), (.455, .110), (.475, .012)]; wall = turned(JP, 120, lambda c: torn(c) > 0); M_ = np.array([[1, 0, 0], [0, np.cos(.10), -np.sin(.10)], [0, np.sin(.10), np.cos(.10)]], np.float32); jar = (wall[0] @ M_.T + JC, wall[1] @ M_.T, wall[2])
    lipj = lambda p: (lambda q: np.minimum(np.hypot(jr(q) - .347, q[..., 1] + .14) - .024, np.minimum(L(q - V(0, .545, 0)) - .056, cap(q, (0, .47, 0), (0, .52, 0), .040, .026))))(jq(p))
    crack = lambda p: (lambda q: np.minimum.reduce([rope(q, [(np.sin(a) * r, -.010 + np.cos(a) * r, float(np.sqrt(max(np.interp(-.010 + np.cos(a) * r, [-.14, 0, .16, .30, .40], [.345, .325, .318, .290, .215]) ** 2 - (np.sin(a) * r) ** 2, .001)))) for a, r in ((a0, .14), (a0 + .16, .22), (a0 - .05, r1))], [.0085, .0065, .002], .001, 4) for a0, r1 in ((.35, .33), (1.25, .30), (-.55, .36), (-1.45, .31), (2.3, .19), (-2.4, .18))]))(jq(p))
    skull = lambda p: (lambda q: smin(ell(q, (0, .030, .020), (.150, .150, .170)), cap(q, (0, .010, .100), (0, -.010, .240), .110, .075), .05))(jq(p))
    up_ = [(0, .010, .180), (0, .015, .420), (0, -.060, .760), (0, -.260, 1.060), (0, -.440, 1.180)]; lo_ = [(0, -.050, .180), (0, -.055, .420), (0, -.130, .720), (0, -.300, .980)]; W3 = V(1.15, 1, 1)
    beaku = lambda p: smax(rope(jq(p) * W3, up_, [.082, .068, .046, .026, .004], .01, 7), -(rope(jq(p) * W3, [(0, y - .050, z) for _, y, z in up_], [.050, .040, .026, .012, .002], .004, 7)), .008); beakl = lambda p: rope(jq(p) * W3, lo_, [.056, .044, .028, .005], .01, 7)
    throat = lambda p: rope(jq(p) * W3, [(0, y - .030, z) for _, y, z in up_[:4]], [.040, .032, .020, .004], .004, 6)
    EY = [((.116, .070, .100), .054), ((.128, .140, .020), .034), ((.142, .040, -.010), .026)]; eyes = lambda p: np.minimum.reduce([L(sx(jq(p)) - V(*c)) - r for c, r in EY]); pupil = lambda p: (lambda q: np.maximum(L(q - V(.116, .070, .100)) - .058, np.hypot((q[..., 1] - .070) * .85, (q[..., 2] - .118) * 3.4) - .036))(sx(jq(p)))
    crest = []
    for k, a in enumerate(np.linspace(-1.25, 1.25, 7)):      # a crest of ferns, folded together under the glass
        pts = [tuple(map(float, jq_inv(JC, V(np.sin(a) * r, y - .05 * abs(a), z)))) for r, y, z in ((.05, .13, -.03), (.13, .27, -.05), (.21, .34, -.10), (.265, .24, -.13))]; crest.append(blade(pts, .036, (0, .2, 1)))
    H = (tuple(JC - V(.42, .30, .42)), tuple(JC + V(.42, .66, .44))); K = (tuple(JC - V(.14, .62, -.10)), tuple(JC + V(.14, .16, 1.30)))
    # it rains in there, and moss has grown along the foot of the glass
    mossj = lambda p: (lambda q: np.maximum(jr(q) - prof(q[..., 1]) + .012, q[..., 1] + .070 - .040 * np.sin(np.arctan2(q[..., 0], q[..., 2]) * 5) - .02 * np.sin(np.arctan2(q[..., 0], q[..., 2]) * 13)))(jq(p)); mossj2 = lambda p: np.maximum(np.maximum(mossj(p), .20 - jr(jq(p))), -.150 - jq(p)[..., 1])
    drop = small(lambda q: cap(q, (0, 0, 0), (0, .06, 0), .0085, .001), .02, .0040, -.02, .08, .5); DR = [(jq_inv(JC, V(np.sin(a) * r, y, np.cos(a) * r)), np.eye(3, dtype=np.float32) * np.float32(R.uniform(.8, 1.4))) for a, r, y in zip(R.uniform(0, 7, 26), R.uniform(.19, .27, 26), R.uniform(-.03, .30, 26))]
    # down on the breast and the neck, all of it small pale leaves
    tuft = strand([(0, 0, 0), (0, .35, .03), (0, .7, .02), (0, 1., -.06)], [.10, .24, .22, .01], .16, (1, 0, 0), 2, 5); f_ = lambda p: smin(body0(p), neck0(p), .12)
    lay = lambda o, dirs, l, w, flow, keep=lambda v: True, stand=.32: fur(f_, o, dirs, l, w, flow, R, .02, stand, keep)
    clear = lambda v: egg(v[None])[0] > .035; DN = lay((0, 1.22, .15), fan(560, 1.), .150, .150, (0, -.8, -.6), lambda v: clear(v) and v[1] < 1.70 and v[2] > -.15) + lay((0, 1.28, -.45), fan(420, 2.), .160, .150, (0, -.5, -.9), lambda v: v[2] <= -.12) ; DN2 = []
    for i in range(17):
        c = V(*smooth(NK, 6)[3 + i]); DN2 += lay(tuple(c), [d for d in fan(60, i) if abs(d[1]) < .45], .115 - .0025 * i, .105 - .0025 * i, (0, -1, -.15), lambda v: v[1] > 1.50 and v[1] < 2.50 and clear(v), .25)
    ruff = [(V(*NK[1]) * .55 + V(*NK[0]) * .45 + V(np.sin(a) * .19, .02 - .05 * np.cos(a), np.cos(a) * .15), aim((np.sin(a) * .9, -.55, np.cos(a) * .9 + .1), R.uniform(.26, .36), .22, 0)) for a in np.linspace(0, 6.1, 20)]
    ring = [(HB + V(np.sin(a) * .215, np.cos(a) * (.31 if np.cos(a) > 0 else .235), .150 - .09 * abs(np.cos(a)) - .06 * abs(np.sin(a))), aim((np.sin(a) * .6, np.cos(a) * .6 - .25, .75), R.uniform(.12, .18), .13, 0)) for a in np.linspace(0, 6.1, 26)]
    # wings of long leaves, held a little open as over a clutch
    WG = {n: [] for n in ("wing_a", "wing_b", "wing_c", "vein")}; arm = smooth([(.300, 1.560, .260), (.520, 1.620, .060), (.660, 1.520, -.240), (.640, 1.380, -.500)], 8); m_ = len(arm)
    def leaf_on(o, d, l, w, drop, part, side=.0): pts = bent(o, d, l, drop, side); s_ = np.cross(V(*d), V(.9, .5, 0)); WG[part].append(blade(pts, w, tuple(s_))); WG["vein"].append(rib([tuple(V(*q) + V(.008, .006, 0)) for q in pts], w, tuple(s_)))
    for row, (n, l0, l1, w, part, out) in enumerate(((13, .62, 1.30, .105, "wing_a", .0), (12, .42, .80, .090, "wing_b", .045), (11, .26, .44, .075, "wing_c", .085))):
        for k in range(n):
            u = k / (n - 1); o = V(*arm[int(u * (m_ - 1))]) + V(out, .02 * row, 0); l = l0 + (l1 - l0) * u; leaf_on(o, (.34 - .10 * u, -1.0 + .55 * u, -.25 - .75 * u), l * R.uniform(.94, 1.06), w * (1 + .1 * u), .10 + .22 * u, part, .10)
    armf = lambda p: rope(sx(p), arm[::4], [.110, .100, .085, .075, .070, .060, .045][:len(arm[::4])], .02, 4)
    def both(ms): m = merge(ms); return merge([m, (m[0] * V(-1, 1, 1), m[1] * V(-1, 1, 1), m[2][:, ::-1])])
    side_ = lambda v: {"wing_l": (v[..., 0] > 0) * 1., "wing_r": (v[..., 0] <= 0) * 1.}
    # a train of reeds, and roots that never found their ground
    TA, TB, TV, RT = [], [], [], []
    for k, a in enumerate(np.linspace(-1.05, 1.05, 11)):
        d = (np.sin(a) * .62, .34 - .20 * abs(a), -1); l = 1.62 - .42 * abs(a) + .12 * (k % 2); pts = bent((np.sin(a) * .12, 1.34, -.80), d, l, .95); s_ = (np.cos(a), -.35 * np.sin(a), 0); (TA if k % 2 else TB).append(blade(pts, .100, s_, 6)); TV.append(rib([tuple(V(*q) + V(0, .010, 0)) for q in pts], .10, s_))
    for a, l in ((-.5, 1.0), (.1, 1.25), (.6, .95)): pts = [(np.sin(a) * .1, 1.18, -.82), (np.sin(a) * .3 + .05, .85, -1.10), (np.sin(a) * .45 - .05, .45, -1.2 - .2 * l), (np.sin(a) * .5, .16, -1.4 - .4 * l)]; RT.append(strand(pts, [.030, .024, .017, .004], 1., (1, 0, 0), 7, 5))
    # the clutch on its back
    CL = [(V(.150, 1.690, -.080), .150, (.22, 1, .05)), (V(-.170, 1.690, -.200), .165, (-.25, 1, -.05)), (V(.050, 1.660, -.430), .135, (.08, 1, -.22))]; CP = [(c, upright(d) * np.float32(r)) for c, r, d in CL]
    pr = lambda y: np.interp(y, [-.6, .2, .8, 1.15, 1.35, 1.42], [1., .97, .85, .55, .22, .0]).astype(np.float32); rr_ = lambda q: np.hypot(q[..., 0], q[..., 2])
    cj = turned([(-.6, 1.), (.2, .97), (.8, .85), (1.15, .55), (1.35, .22), (1.42, .02)], 40); cl = small(lambda q: np.minimum(np.hypot(rr_(q) - 1., q[..., 1] + .58) - .075, L(q - V(0, 1.55, 0)) - .17), 1.15, .055, -.75, 1.8, .4)
    cs = small(lambda q: np.maximum(rr_(q) - .92, np.maximum(-.55 - q[..., 1], q[..., 1] + .20 - .10 * np.sin(q[..., 0] * 5) * np.sin(q[..., 2] * 5))), 1., .07, -.65, .0, .4)
    sprout = merge([strand([(0, -.25, 0), (.04, .1, .02), (0, .45, 0)], [.05, .045, .03], 1., (1, 0, 0), 4, 5)] + [strand([(0, .35, 0), (np.sin(a) * .25, .62, np.cos(a) * .25), (np.sin(a) * .50, .66, np.cos(a) * .50), (np.sin(a) * .62, .50, np.cos(a) * .62)], [.05, .17, .15, .01], .18, (np.cos(a), 0, -np.sin(a)), 3, 5) for a in (0.4, 2.5, 4.6)]); bud = small(lambda q: ell(q, (0, .66, 0), (.13, .19, .13)), .2, .035, .4, .95, .5)
    nestb = [(V(np.sin(a) * r, y, -.22 + np.cos(a) * r * 1.35), aim((np.cos(a) * s, R.uniform(-.05, .25), -np.sin(a) * s), R.uniform(.24, .38), .055, a)) for a, r, y, s in zip(R.uniform(0, 7, 90), R.uniform(.24, .38, 90), R.uniform(1.58, 1.70, 90), R.choice([-1, 1], 90))]
    # labels the gardeners wrote, on a string round the neck
    SC = V(0, 1.900, .690); ST = V(0, .97, .10); SU = V(1, 0, 0); SW = np.cross(SU, ST); string = lambda p: np.hypot(np.hypot((p - SC) @ SU, (p - SC) @ SW) - .150, (p - SC) @ ST) - .013
    TG = [(SC + SU * np.sin(a) * .165 + SW * np.cos(a) * .165, a) for a in (-1.9, -1.0, -.2, .7, 1.6)]; tagm = solid(lambda p: np.maximum(np.maximum(np.maximum(np.abs(p[..., 0]) - .042, (np.abs(p[..., 0]) * .8 + p[..., 1] + .055 - .055)), np.maximum(-.21 - p[..., 1], np.abs(p[..., 2]) - .009)), .012 - np.hypot(p[..., 0], p[..., 1] + .040)), (-.06, -.23, -.02), (.06, .02, .02), .0070, .4); mark = solid(lambda p: np.minimum.reduce([np.maximum(np.maximum(np.abs(p[..., 1] - y) - .0045, np.abs(p[..., 0]) - .026), np.abs(p[..., 2]) - .012) for y in (-.095, -.125, -.155)]), (-.04, -.18, -.02), (.04, -.07, .02), .0050, .6)
    face_ = lambda c: V(c[0] - SC[0], 0, c[2] - SC[2] + .02); TT = [(c + V(0, .0, 0), frame(tuple(face_(c) + V(0, .15, 0)))) for c, a in TG]
    flow = small(lambda q: np.maximum(rr_(q) - .5 * (1 + .30 * np.cos(np.arctan2(q[..., 0], q[..., 2]) * 5)), np.abs(q[..., 1] - .5 * rr_(q)) - .10) * .7, .75, .06, -.2, .6, .5); FP = [(V(*o), upright(d) * np.float32(k)) for o, d, k in (((.66, 1.60, -.05), (.5, 1, .1), .085), ((.70, 1.56, -.22), (.7, 1, 0), .065), ((-.62, 1.63, .0), (-.5, 1, .2), .080), ((-.72, 1.54, -.28), (-.8, 1, -.1), .070), ((.24, 1.50, -.76), (.3, 1, -.6), .075), ((-.10, 1.52, -.84), (-.1, 1, -.7), .085))]
    B = [("root", None, (0, 0, 0)), ("body", 0, (0, 1.20, -.10)), ("neck", 1, (0, 1.560, .440)), ("neck_2", 2, (0, 2.080, .690)), ("head", 3, (0, 2.440, .510)), *limbs(FL[0], BL[0]), ("wing_l", 1, (.300, 1.560, .200)), ("wing_r", 1, (-.300, 1.560, .200)), ("tail_1", 1, (0, 1.32, -.76))]
    P = {"skin": (whole, *A, .0165, wt), "hollow": (hollow, (-.26, .84, .16), (.26, 1.56, .66), .0095, "body"), "glow": (glow_, (-.26, .84, .16), (.26, 1.56, .66), .0075, "body"), "heart": (heart_, (-.12, 1.0, .18), (.12, 1.3, .42), .0100, "body"), "down": (inst(tuft, DN), 0, 0, 0, "body"), "neckdown": (inst(tuft, DN2), 0, 0, 0, wt), "ruff": (inst(tuft, ruff), 0, 0, 0, "neck"), "ring": (inst(tuft, ring), 0, 0, 0, "body"),
         "leg": (legs_, (-.56, .02, -.84), (.56, 1.22, .36), .0095, lw), "scute": (scute, (-.46, .08, -.80), (.46, .66, .28), .0085, lw), "toe": (toes, (-.72, -.01, -.82), (.72, .14, .62), .0085, lw), "claw": (claw_, (-.80, -.02, -.92), (.80, .06, .70), .0070, lw),
         "jar": (jar, 0, 0, 0, "head"), "jarlip": (lipj, *H, .0090, "head"), "crack": (crack, *H, .0062, "head"), "skull": (skull, *H, .0100, "head"), "beak": (beaku, *K, .0085, "head"), "beakl": (beakl, *K, .0085, "head"), "throat": (throat, *K, .0085, "head"), "eye": (eyes, *H, .0075, "head"), "pupil": (pupil, *H, .0055, "head"), "crest": (merge(crest), 0, 0, 0, "head"), "mossj": (mossj2, *H, .0105, "head"), "rain": (inst(drop, DR), 0, 0, 0, "head"),
         **{k: (both(v), 0, 0, 0, side_) for k, v in WG.items()}, "arm": (armf, (-.80, 1.22, -.62), (.80, 1.78, .42), .0115, side_), "tail_a": (merge(TA), 0, 0, 0, "tail_1"), "tail_b": (merge(TB), 0, 0, 0, "tail_1"), "tailvein": (merge(TV), 0, 0, 0, "tail_1"), "root_": (merge(RT), 0, 0, 0, "tail_1"),
         "cloche": (inst(cj, CP), 0, 0, 0, "body"), "clochelip": (inst(cl, CP), 0, 0, 0, "body"), "soil": (inst(cs, CP), 0, 0, 0, "body"), "sprout": (inst(sprout, CP), 0, 0, 0, "body"), "bud": (inst(bud, CP), 0, 0, 0, "body"), "twig": (inst(tuft, nestb), 0, 0, 0, "body"),
         "string": (string, (-.20, 1.80, .48), (.20, 2.00, .90), .0065, "neck"), "tag": (inst(tagm, TT), 0, 0, 0, "neck"), "mark": (inst(mark, TT), 0, 0, 0, "neck"), "bloom": (inst(flow, FP), 0, 0, 0, "body")}
    make("garredoma", B, P, None, .24, lambda v, k: v * 3.0)
def jq_inv(c, q, a=.10): y, z = q[1], q[2]; return c + V(q[0], y * np.cos(a) - z * np.sin(a), y * np.sin(a) + z * np.cos(a))

if __name__ == "__main__": garredoma()

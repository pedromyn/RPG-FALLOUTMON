"""Sculpts Basinback, the guardian of the first village's spring: an old snapping tortoise that has carried the square's broken fountain for so long that they grew together.
It walks upright, keeps the water running and swings a piece of the fountain on its own bronze pipe as a hammer.
Writes godot/showcase/basinback.glb with a face sheet.
Usage: python tools/sculpt/basinback.py
"""
from mapinguard import balls, bend, every, least, most, turn_, unit, xyz
from ruined import rough
from seaside import *

SIZE = .50                                         # it is sculpted twice as large as it is written
pebbles = lambda p, a=.012: a * np.maximum(0, np.sin(p[..., 0] * 23) * np.sin(p[..., 1] * 25 + 1) * np.sin(p[..., 2] * 24 + 2))
at = lambda c: tuple(map(float, c))

# ---- the tortoise ------------------------------------------------------
torso = lambda p: smin(ell(p, (0, 1.05, .04), (.80, .72, .66)), ell(p, (0, 1.58, -.06), (.88, .50, .60)), .25)
def front(x, y, off=0.): return next((z for z in np.linspace(1.2, 0, 480) if torso(V(x, y, z)[None])[0] < off), .1)
skull = lambda p: smin(smin(ell(p, (0, 1.86, .80), (.43, .32, .44)), ell(p, (0, 1.73, 1.10), (.275, .205, .245)), .10), ell(sx(p), (.17, 1.60, .92), (.24, .15, .32)), .08)
neck = lambda p: cap(p, (0, 1.42, .22), (0, 1.76, .66), .46, .37) - .018 * np.sin(p[..., 2] * 34 + p[..., 1] * 20)
tail = lambda p: rope(p, [(0, .72, -.50), (0, .48, -.92), (.05, .26, -1.28), (.16, .20, -1.62), (.32, .26, -1.88)], [.30, .24, .16, .09, .010], .03, 5)
legs = lambda p: (lambda q: smax(smin(cap(q, (.46, .66, .02), (.58, .24, .10), .37, .27), ell(q, (.60, .13, .22), (.27, .16, .34)), .10), .012 - q[..., 1], .02))(sx(p))
AR = [(-.80, 1.70, .06), (-1.30, 1.20, .10), (-1.24, 1.05, .66)]; AL = [(.80, 1.70, .06), (1.34, 1.06, .08), (1.26, .40, .56)]      # the right arm holds the hammer, the left one leans on its fist
def limb(A, r): return lambda p: smin(smin(cap(p, A[0], A[1], r[0], r[1]), cap(p, A[1], A[2], r[1] * .95, r[2]), .08), ell(p, tuple(V(*A[1]) * .45 + V(*A[2]) * .55), (r[2] * 1.12,) * 3), .10)
fist_l = lambda p: smin(ell(p, (1.24, .27, .66), (.29, .25, .27)), least(*[ell(p, (1.24 + x, .17, .84), (.090, .155, .125)) for x in (-.19, 0, .19)]), .04)
GRIP, HU = V(-1.27, 1.04, .80), unit(-.26, .95, .12)
def fist_r(p):                                     # fingers closed round the pipe
    q = p - GRIP; y = q @ HU; r = np.sqrt(np.maximum((q * q).sum(-1) - y * y, 0)); return smin(ell(p, tuple(GRIP + V(.02, 0, -.08)), (.21, .23, .21)), least(*[np.hypot(r - .125, y - h) - .078 for h in (-.15, 0, .15)]), .04)
arm_r, arm_l = (lambda p: smin(limb(AR, (.34, .30, .26))(p), fist_r(p), .06) - pebbles(p)), (lambda p: smax(smin(limb(AL, (.34, .31, .29))(p), fist_l(p), .08), .012 - p[..., 1], .02) - pebbles(p))
trunk = lambda p: smin(smin(torso(p), neck(p), .12), tail(p), .10) - pebbles(p)
head = lambda p: skull(p) - pebbles(p, .010) * np.clip((.92 - p[..., 2]) * 8, 0, 1)
back_head = lambda v: (lambda h: {"head": h, "body": 1 - h})(ss(.36, .66, v[:, 2]) * ss(1.25, 1.5, v[:, 1]))
def specks(f, seed, lo, hi, n=26):                 # pale spots, large and small, on the skin f
    g = np.random.default_rng(seed); S = [(V(*g.uniform(lo, hi)), g.uniform(.030, .085)) for _ in range(n)]; return paint(f, lambda p: least(*[L(p - c) - r for c, r in S]) + rough(p, .008, .5), .014)
def trunk_skin(v): h, t = ss(.36, .66, v[:, 2]) * ss(1.25, 1.5, v[:, 1]), ss(-.62, -1.0, v[:, 2]) * (v[:, 1] < .95); return {"head": h, "tail_1": t, "body": 1 - h - t}
plastron = paint(lambda p: torso(p) - pebbles(p), lambda p: most((np.hypot(p[..., 0] / .60, (p[..., 1] - 1.12) / .66) - 1) * .5, .05 - p[..., 2], .013 - np.abs(p[..., 0]), .013 - np.abs(every(p[..., 1] - .30 * np.abs(p[..., 0]) - .04, .27))), .022)

# the head of a snapping turtle: a hooked beak, tusks that stick up, brows that grow into horns
lip = lambda p: 1.655 - .62 * p[..., 0] ** 2 + .05 * np.maximum(0, 1 - np.abs(np.abs(p[..., 0]) - .20) / .10)
beak = lambda p: smin(np.maximum(np.abs(skull(p)) - .026, most(lip(p) - p[..., 1], p[..., 1] - 1.775 + .9 * p[..., 0] ** 2 + .05 * np.abs(np.sin(p[..., 0] * 13)), 1.00 - p[..., 2])), rope(p, [(0, 1.76, 1.31), (0, 1.66, 1.375), (0, 1.53, 1.36)], [.050, .078, .008], .02, 5), .04)
grim = lambda p: np.maximum(np.abs(skull(p)) - .018, np.maximum(np.abs(p[..., 1] - lip(p)) - .015, .95 - p[..., 2]))
tusks = lambda p: rope(sx(p), [(.215, 1.585, 1.13), (.235, 1.68, 1.215), (.232, 1.80, 1.215)], [.052, .046, .006], .02, 5)
nares = lambda p: ell(sx(p), (.060, 1.815, 1.325), (.022, .016, .030))
horns = lambda p: np.minimum(rope(sx(p), [(.09, 1.975, 1.205), (.22, 2.055, 1.150), (.40, 2.080, .900), (.58, 2.150, .600), (.68, 2.300, .400)], [.040, .078, .090, .070, .008], .02, 6), rope(sx(p), [(.37, 1.70, .72), (.53, 1.68, .52), (.62, 1.76, .32)], [.090, .070, .008], .02, 5)) - .008 * np.sin(p[..., 2] * 60)
crown = lambda p: least(*[cap(p, (0, y - .06, z + .05), (0, y + h, z - .09), .085, .010) for y, z, h in ((2.13, 1.00, .10), (2.16, .80, .15), (2.12, .58, .12))])
def scales(p):                                     # keeled scales down the arms, the shins and the tail
    d = FAR(p)
    for A, r, n in ((AR, .29, 5), (AL, .29, 6)):
        a, b, c = map(lambda q: V(*q), A); o = unit(np.sign(A[0][0]), .15, -.35)
        for i in range(n): k = (i + .5) / n * 2; m = a + (b - a) * k if k < 1 else b + (c - b) * (k - 1); e = m + o * (r + .02); t = (b - a if k < 1 else c - b); t = t / np.linalg.norm(t); d = np.minimum(d, cap(p, at(e - t * .12 - o * .08), at(e + t * .10 + o * .10), .150, .014))
    T = smooth([(0, .72, -.50), (0, .48, -.92), (.05, .26, -1.28), (.16, .20, -1.62), (.32, .26, -1.88)], 3)
    for i, c in enumerate(T[2:-1]): h = .26 - .20 * i / 9; d = np.minimum(d, cap(p, at(V(*c) + V(0, h * .55, 0)), at(V(*c) + V(0, h * 1.5, -.10)), .075 - .005 * i, .008))
    return d
def scale_skin(v): x = v[:, 0]; t = np.maximum(ss(-.70, -.80, v[:, 2]), 0) * (np.abs(x) < .5); r, l = bend(AR, "r")(v), bend(AL, "l")(v); return {"tail_1": t, **{k: w * (x < 0) * (1 - t) for k, w in r.items()}, **{k: w * (x > 0) * (1 - t) for k, w in l.items()}}
claws_l = lambda p: least(*[rope(p, [(1.24 + x, .16, .93), (1.24 + x * 1.1, .15, 1.05), (1.24 + x * 1.15, .03, 1.12)], [.062, .052, .006], .02, 4) for x in (-.19, 0, .19)])
claws_r = lambda p: least(*[(lambda c: rope(p, [at(c + V(.10, 0, .12)), at(c + V(.17, 0, .10)), at(c + V(.21, -.03, .0))], [.050, .040, .006], .02, 4))(GRIP + HU * h) for h in (-.15, 0, .15)])
toes = lambda p: least(*[rope(sx(p), [(.60 + x, .13, .50), (.60 + x * 1.2, .13, .60), (.60 + x * 1.3, .02, .68)], [.068, .056, .006], .02, 4) for x in (-.16, 0, .16)])

# ---- a shell of stone and glazed tiles ---------------------------------
dome = lambda p: smax(ell(p, (0, 1.46, -.42), (1.00, .94, .74)), p[..., 2] + .16 + .10 * np.abs(p[..., 1] - 1.4), .06)
lip_ = lambda p: np.hypot(np.hypot(p[..., 0] / 1.0, (p[..., 1] - 1.45) / .945) - .985, (p[..., 2] + .20 + .10 * np.abs(p[..., 1] - 1.4)) * .95) - .105 - .016 * np.cos(np.arctan2(p[..., 0], p[..., 1] - 1.45) * 22)
HX = .56; PL = np.array([(HX * (i + .5 * (j % 2)), HX * .866 * j) for i in range(-4, 5) for j in range(-4, 5) if np.hypot(i + .5 * (j % 2), .866 * j) < 3.6], np.float32)
def unroll(p):                                     # the dome laid flat from the middle of the back, so that the plates keep their size at the sides
    n = (p - V(0, 1.46, -.42)) / V(1.00, .94, .74); n = n / np.maximum(L(n), 1e-6)[..., None]; h = np.hypot(n[..., 0], n[..., 1]); k = .90 * np.arctan2(h, -n[..., 2]) / np.maximum(h, 1e-6); return n[..., 0] * k, n[..., 1] * k
def plates(p):                                     # distance to the next seam, and the place on the nearest plate
    x, y = unroll(p); d = np.stack([np.hypot(x - a, y - b) for a, b in PL]); i = d.argmin(0); s = np.partition(d, 1, 0); return (s[1] - s[0]) * .5, x - PL[i, 0], y - PL[i, 1]
def carapace(p): e = plates(p)[0]; return smin(dome(p) - .055 * np.clip(e / .05, 0, 1) - rough(p, .003, .8), lip_(p), .04)
def tiles(p): e, u, v = plates(p); return most(np.abs(dome(p) - .062) - .018, .062 - e, p[..., 2] + .30, .010 - lip_(p))
def glaze(p):                                      # a border, a flower with four petals and a dot, painted in cobalt
    e, u, v = plates(p); r, a = np.hypot(u, v), np.arctan2(u, v); art = least(np.abs(e - .088) - .011, np.maximum(r - .155 * np.abs(np.cos(2 * a)) ** .6, .030 - r), np.abs(r - .175) - .009 + .05 * (np.abs(np.cos(2 * a)) > .55), r - .014); return most(np.abs(dome(p) - .070) - .018, art, .070 - e, p[..., 2] + .30, .014 - lip_(p))
ST = [((.66, 1.98, -.66), (.80, .42, -.42), .52, .150), ((-.68, 1.92, -.68), (-.78, .46, -.45), .40, .145), ((.80, 1.26, -.74), (.80, -.05, -.62), .42, .125), ((-.80, 1.24, -.74), (-.80, .02, -.62), .54, .130), ((.02, 1.45, -1.12), (.04, .20, -1.0), .36, .140)]
def stumps(p):                                     # broken columns of the old square, the spikes of its shell
    d = FAR(p)
    for i, (c, n, l, r) in enumerate(ST):
        n = unit(*n); q = p - V(*c); s = q @ n; o = unit(*np.cross(n, (0, 1, .1))); w = np.cross(n, o); x, y = q @ o, q @ w; k, a = np.hypot(x, y), np.arctan2(x, y); top = l + .07 * np.sin(x * 21 + i) + .06 * np.sin(y * 25 + i * 2)
        d = np.minimum(d, least(smax(most(k - r + .020 * np.abs(np.cos(a * 5)), -.15 - s), (s - top) * .75, .012), smax(k - r - .040, np.abs(s - .13) - .040, .015), smax(k - r - .018, np.abs(s - .205) - .022, .01)))
    return d

# ---- the fountain ------------------------------------------------------
FB = V(0, 2.12, -.44); fq = lambda p: tilt(p, FB, -.13, .07); rad = lambda q: np.hypot(q[..., 0], q[..., 2]); ang = lambda q: np.arctan2(q[..., 0], q[..., 2]); prof = lambda q, y, r: np.interp(q[..., 1], y, r).astype(np.float32)
def out_(c):                                       # from the leaning fountain's own space back to the world
    a, b = .07, -.13; x, y = c[0] * np.cos(a) - c[1] * np.sin(a), c[0] * np.sin(a) + c[1] * np.cos(a); return V(x, y * np.cos(b) - c[2] * np.sin(b), y * np.sin(b) + c[2] * np.cos(b)) + FB
bites = lambda q: least(L(q - V(.62, .56, .52)) - .22, L(q - V(-.80, .54, -.10)) - .17, L(q - V(.10, .60, -.86)) - .20, L(q - V(-.36, 1.05, .20)) - .13) + rough(q, .022, .45)
def bowl(q):                                       # the great bowl, fluted below and scalloped at the rim
    r, a, y = rad(q), ang(q), q[..., 1]; f = np.abs(np.cos(a * 7)); d = smax((r - prof(q, [-.10, .06, .16, .30, .46], [.36, .34, .44, .72, .84]) - .045 * f) * .75, most(y - .47 - .035 * f, -.40 - y), .02)
    d = smin(d, np.hypot(r - .85 - .045 * f, y - .46 - .035 * f) - .050, .02); return smax(smax(d, -np.maximum(r - .70 - .03 * f, .33 - y), .02), -bites(q), .012)
def pillar(q):
    r, a, y = rad(q), ang(q), q[..., 1]; d = smax(r - prof(q, [.2, .36, .44, .56, .68, .76], [.24, .20, .12, .165, .10, .12]) , np.abs(y - .55) - .28, .02)
    f = np.abs(np.cos(a * 5)); cup = smax((r - prof(q, [.74, .80, .90, .99], [.10, .22, .40, .45]) - .025 * f) * .8, np.abs(y - .875) - .125, .015); cup = smin(cup, np.hypot(r - .445 - .025 * f, y - .995) - .034, .015); return smin(d, smax(smax(cup, -np.maximum(r - .39, .92 - y), .015), -bites(q), .012), .02)
stone = lambda p: (lambda q: np.minimum(bowl(q), pillar(q)))(fq(p))
band = lambda p: (lambda q: most(np.abs(bowl(q)) - .012, np.abs(q[..., 1] - .345) - .062, .02 - bites(q), prof(q, [.16, .30, .46], [.44, .72, .84]) - .02 - rad(q)))(fq(p))      # a ring of glazed tiles under the rim
def band_art(p): q = fq(p); u, v = every(ang(q), np.pi / 14) * .78, q[..., 1] - .345; return most(np.abs(bowl(q)) - .020, .025 - bites(q), prof(q, [.16, .30, .46], [.44, .72, .84]) - .03 - rad(q), least(np.abs(np.abs(v) - .052) - .008, np.abs(np.abs(u) + np.abs(v) - .048) - .011, np.abs(u) + np.abs(v) - .016))
def fish(p):                                       # a bronze fish on its head, with its tail in the air
    q = fq(p); d = rope(q, [(0, 1.02, .16), (0, 1.03, .02), (0, 1.14, -.10), (.0, 1.30, -.09), (.0, 1.42, .0), (0, 1.50, .07)], [.085, .125, .125, .085, .045, .030], .02, 6); d = smin(d, np.hypot(np.hypot(q[..., 0], q[..., 1] - 1.02) - .055, q[..., 2] - .20) - .030, .02)
    x, y, z = np.abs(q[..., 0]), q[..., 1] - 1.50, q[..., 2] - .07 - .3 * (q[..., 1] - 1.5); tail_ = smax(most(x - .05 - .75 * y, y - .10 - .75 * x, -.03 - y), np.abs(z) - .022, .012); fin = smax(np.hypot((q[..., 1] - 1.20) / .16, (q[..., 2] + .20) / .10) - 1, np.abs(q[..., 0]) * 8 - .15, .1) * .10; side = ell(sx(q), (.135, 1.09, -.02), (.030, .055, .090)); return least(smin(d, tail_, .02), fin, side)
wets = lambda p: (lambda q: np.minimum(smax(rad(q) - .76, np.abs(q[..., 1] - .40 - .006 * np.sin(rad(q) * 60)) - .025, .01), smax(rad(q) - .40, np.abs(q[..., 1] - .955 - .004 * np.sin(rad(q) * 70)) - .02, .01)))(fq(p))
def falls(p):                                      # the fountain runs again once it is well
    q = fq(p); d = rope(q, [(0, 1.02, .20), (0, 1.07, .34), (0, .98, .50), (0, .70, .60), (0, .40, .63)], [.035, .040, .045, .055, .070], .02, 5)
    for i in range(1, 7): a = i * 2 * np.pi / 7; s, c = np.sin(a), np.cos(a); d = np.minimum(d, rope(q, [(.40 * s, 1.00, .40 * c), (.52 * s, 1.00, .52 * c), (.60 * s, .80, .60 * c), (.64 * s, .40, .64 * c)], [.030, .045, .050, .065], .02, 5))
    for a, l in ((.86, .95), (-1.70, 1.15), (3.05, 1.30), (2.3, .8), (-2.4, .8)): s, c = np.sin(a), np.cos(a); d = np.minimum(d, rope(q, [(.74 * s, .44, .74 * c), (.94 * s, .50, .94 * c), (1.08 * s, .28, 1.08 * c), (1.15 * s, .44 - l, 1.15 * c)], [.06, .075, .070, .040], .02, 5))
    return d - .010 * np.sin(q[..., 1] * 42)

# ---- the hammer: a drum of the fountain on its bronze pipe --------------
HC = GRIP + HU * 1.10; HD = V(-.42, 0, .90); HD = HD - HU * (HD @ HU); HD = HD / np.linalg.norm(HD); HS = np.cross(HU, HD)
def ham(p): q = p - HC; s, u, v = q @ HD, q @ HU, q @ HS; return s, np.hypot(u, v), np.arctan2(u, v), u, v
def drum(p): s, r, a, u, v = ham(p); chip = L(p - HC - HD * .50 - HU * .28 + HS * .16) - .17 + rough(p, .02, .5); return smax(smax(r - np.interp(np.abs(s), [0, .24, .34, .52], [.27, .27, .36, .36]).astype(np.float32) + .022 * np.abs(np.cos(a * 6)) * (np.abs(s) < .27), np.abs(s) - .50, .03), -chip, .015)
def hoops(p): s, r, a, u, v = ham(p); return least(smax(np.abs(r - .335) - .050, np.abs(np.abs(s) - .335) - .042, .012), smax(r - .33, np.abs(s) - .070, .015), np.hypot(every(a, np.pi / 4) * r, np.hypot(r - .388, np.abs(s) - .335)) - .026)
face_t = lambda p: (lambda s, r, a, u, v: most(np.abs(np.abs(s) - .505) - .014, r - .285, .0 - drum(p) - .020))(*ham(p))
face_b = lambda p: (lambda s, r, a, u, v: most(np.abs(np.abs(s) - .512) - .016, least(np.abs(r - .255) - .014, np.maximum(r - .205 * np.abs(np.cos(2 * a)) ** .6, .045 - r), r - .022), .0 - drum(p) - .024))(*ham(p))
def pipe(p):
    q = p - GRIP; y = q @ HU; r = np.sqrt(np.maximum((q * q).sum(-1) - y * y, 0)); end = GRIP - HU * .78; d = least(smax(r - .062, np.abs(y - .15) - .92, .01), *[smax(r - .098, np.abs(y - h) - .045, .012) for h in (-.72, -.34, .42, 1.50)])
    return least(d, L(p - GRIP - HU * 1.56) - .085, rope(p, [at(end), at(end - HU * .10 + V(0, 0, .03)), at(end - HU * .13 + V(0, 0, .16)), at(end - HU * .20 + V(0, 0, .22))], [.062, .062, .062, .075], .02, 5))          # it ends in a tap
WRAP = lambda p: (lambda y, r: smax(r - .078 - .008 * np.sin(y * 90), np.abs(y) - .28, .01))(*(lambda q: (q @ HU, np.sqrt(np.maximum((q * q).sum(-1) - (q @ HU) ** 2, 0))))(p - GRIP))

# ---- what a keeper of the spring wears ----------------------------------
waist = lambda p: .72 + .10 * p[..., 2] + .02 * np.sin(turn_(p, r=1.) * 3)
def belt(p): a = turn_(p, r=1.); y = p[..., 1] - waist(p) - .06; return np.hypot((torso(p) - .055) * .9, y + .045 * np.sin(a * 24 + 0)) - .056
def belt2(p): a = turn_(p, r=1.); y = p[..., 1] - waist(p) - .06; return least(np.hypot((torso(p) - .065) * .9, y - .045 * np.sin(a * 24)) - .056)
FZ = front(0, .74, .10)
def flap(p, o=0.):                                 # a long apron in front and a shorter one behind
    x, y, z = xyz(p); k = np.clip(.80 - y, 0, 1); hem = .20 + .06 * np.sin(x * 9 + 1) + .05 * np.maximum(0, np.sin(x * 23)); zf = FZ - .02 + .10 * k + .030 * np.sin(x * 13 + k * 3) * k - .45 * x * x
    return smax(most(np.abs(z - zf - o) - .024, np.abs(x) - .30 - .12 * k, y - .82, hem - y), -FAR(p), .001) * .9
def crest(p):                                      # a drop over two waves
    x, y, _ = xyz(p); t = np.clip((y - .46) / .20, 0, 1); drop = np.where(y > .46, np.abs(x) - .085 * (1 - t) ** .75, np.hypot(x, y - .46) - .085); wave = least(*[np.abs(y - h - .020 * np.sin(x * 26)) - .013 + 9 * (np.abs(x) > .235) for h in (.345, .285)]); return np.maximum(flap(p, .010), np.minimum(np.where(y > .66, 9., drop), wave))
trim = lambda p: (lambda x, y, z: np.maximum(flap(p, .008), np.abs(np.abs(x) - .265 - .12 * np.clip(.80 - y, 0, 1)) - .014))(*xyz(p))
WC = V(0, .775, front(0, .775, .15) + .02)
def valve(p, part):                                # the red wheel that once opened the spring is its buckle
    q = p - WC; r, a, w = np.hypot(q[..., 0], q[..., 1]), np.arctan2(q[..., 0], q[..., 1]), q[..., 2]; return least(np.hypot(r - .175 - .008 * np.cos(a * 5), w - .035) - .034, smax(np.maximum(np.abs(every(a, 2 * np.pi / 5)) * r - .022, r - .17), np.abs(w - .03) - .018, .008)) if part == 0 else least(ell(q, (0, 0, .045), (.052, .052, .050)), smax(r - .10, np.abs(w + .03) - .03, .01))

# ---- what grows on it ---------------------------------------------------
lumps = lambda p: .020 * np.sin(p[..., 0] * 15 + 1) * np.sin(p[..., 2] * 17) + .012 * np.sin(p[..., 0] * 37 + p[..., 2] * 33) * np.sin(p[..., 1] * 31)
def moss(p):
    base = np.minimum(stone(p), np.minimum(carapace(p), stumps(p))); spot = least(*[L(p - V(*c)) - r for c, r in ((out_(V(-.62, .48, .55)), .26), (out_(V(.80, .46, -.30)), .28), (out_(V(.34, 1.0, -.25)), .16), ((-.62, 2.12, -.30), .24), ((.92, 2.02, -.78), .20), ((.80, 1.90, -.20), .18), ((-.98, 1.52, -.40), .20), ((.30, 2.05, -1.0), .25))]); return smax(base - .032 - lumps(p), spot + 2.4 * lumps(p), .02)
VN = [(-.95, .80, .82), (-.62, .52, .5), (1.32, .92, .7), (1.75, .58, .5), (2.5, .85, .9), (-2.3, .70, .8), (3.4, .55, .6)]
VP = [([at(out_(V((.86 + .06 * np.sin(k * 5 + a)) * np.sin(a + .10 * np.sin(k * 6 + a)), .50 - l * k, (.86 + .06 * np.sin(k * 5 + a)) * np.cos(a + .10 * np.sin(k * 6 + a))))) for k in np.linspace(0, 1, 6)], a) for a, l, _ in VN]
vine = lambda p: least(*[chain(p, pts, [.020] * 5 + [.008], .01) for pts, a in VP])
def leaf(p):
    d = FAR(p)
    for pts, a in VP:
        for i, c in enumerate(smooth(pts, 2)[1:]): s = 1 if i % 2 else -1; q = p - V(*c); t = V(np.cos(a), 0, -np.sin(a)) * s; n = V(np.sin(a), 0, np.cos(a)); u, v, w = q @ t, q[..., 1], q @ n; d = np.minimum(d, ell(np.stack([u - .055, v + .03 + .4 * u, w - .02], -1), (0, 0, 0), (.075, .046, .022)))
    return d
LY = out_(V(.42, .50, .62)); LQ = lambda p: tilt(p, LY, .55, -.35)      # a water lily that never closed, on the broken side of the bowl
def petals(p):
    q = LQ(p); d = FAR(p)
    for n, tip, h, o in ((8, .20, .06, 0.), (6, .13, .14, .4)):
        for i in range(n): a = i * 2 * np.pi / n + o; s, c = np.sin(a), np.cos(a); u, w = q[..., 0] * s + q[..., 2] * c, q[..., 0] * c - q[..., 2] * s; d = np.minimum(d, ell(np.stack([w, q[..., 1] - h - .5 * (u - tip * .6), u - tip * .62], -1), (0, 0, 0), (.052, .020, tip * .62)))
    return d
pollen = lambda p: ell(LQ(p), (0, .10, 0), (.048, .050, .048))
pad = lambda p: (lambda q: smax(np.hypot(q[..., 0], q[..., 2]) - .25, np.abs(q[..., 1] - .01 - .5 * q[..., 0] ** 2) - .016, .01))(LQ(p))

def build_():
    leg = lambda s: (s * .46, .74, .02)
    B = [("root", None, (0, 0, 0)), ("body", 0, (0, .72, 0)), ("head", 1, (0, 1.62, .38)), ("reach_l", 1, AL[0]), ("fore_l", 3, AL[1]), ("reach_r", 1, AR[0]), ("fore_r", 5, AR[1]), ("hammer", 6, at(GRIP)), ("leg_l", 0, leg(1)), ("leg_r", 0, leg(-1)), ("tail_1", 1, (0, .66, -.62)), ("apron", 1, (0, .80, float(FZ))), ("valve", 1, at(WC)), ("fountain", 1, at(FB))]
    X = lambda c, *r: (tuple(np.array(at(c)) - r), tuple(np.array(at(c)) + r)); T = ((-1.0, .20, -2.0), (1.0, 2.25, 1.10)); H = ((-.52, 1.34, .30), (.52, 2.26, 1.42)); C = ((-1.20, .38, -1.35), (1.20, 2.50, .02)); F = ((-1.06, 1.66, -1.50), (1.06, 3.92, .56)); M = X(HC, .72, .56, .72); G = X(GRIP, .42, .42, .42); W = ((-1.0, .50, -.85), (1.0, 1.05, .95)); A = ((-.50, .06, .40), (.50, .90, 1.05)); HN = ((-.78, 1.55, .20), (.78, 2.40, 1.30)); FT = ((-1.35, .85, -1.85), (1.35, 3.60, .95))
    P = {"skin": (trunk, *T, .0190, trunk_skin), "skin_b": (head, *H, .0140, "head"), "skin_c": (arm_r, (-1.75, .70, -.40), (-.35, 2.10, 1.15), .0165, bend(AR, "r")), "skin_d": (arm_l, (.35, -.01, -.40), (1.80, 2.10, 1.05), .0165, bend(AL, "l")), "skin_e": (legs, (-1.0, -.01, -.45), (1.0, 1.10, .65), .0180, "leg_"),
        "speck": (specks(arm_r, 4, (-1.55, .95, -.25), (-.70, 1.98, .45), 90), (-1.75, .70, -.40), (-.35, 2.10, 1.15), .0125, bend(AR, "r")), "speck_b": (specks(arm_l, 7, (.70, .45, -.25), (1.65, 1.98, .55), 130), (.35, -.01, -.40), (1.80, 2.10, 1.05), .0125, bend(AL, "l")), "speck_c": (specks(legs, 9, (-.95, .25, -.35), (.95, .80, .42), 110), (-1.0, -.01, -.45), (1.0, 1.10, .65), .0125, "leg_"),
        "belly": (plastron, (-.72, .40, .0), (.72, 1.85, .85), .0130, "body"), "beak": (beak, (-.40, 1.45, .95), (.40, 1.86, 1.48), .0085, "head"), "grim": (grim, (-.50, 1.40, .72), (.50, 1.76, 1.40), .0080, "head"), "nares": (nares, (-.10, 1.78, 1.26), (.10, 1.85, 1.37), .0060, "head"), "tusk": (tusks, (-.32, 1.50, 1.05), (.32, 1.82, 1.30), .0080, "head"), "horn": (horns, *HN, .0110, "head"), "crown": (crown, (-.10, 2.00, .42), (.10, 2.36, 1.14), .0100, "head"),
        "scale": (scales, (-1.90, .10, -1.95), (1.90, 2.15, .80), .0150, scale_skin), "claw": (claws_l, (.92, .0, .85), (1.56, .26, 1.18), .0090, "fore_l"), "claw_b": (claws_r, *G, .0085, "hammer"), "claw_c": (toes, (-.92, .0, .42), (.92, .22, .74), .0095, "leg_"),
        "shell": (carapace, *C, .0165, "body"), "tile": (tiles, *C, .0125, "body"), "glaze": (glaze, *C, .0085, "body"), "stump": (stumps, (-1.40, .85, -1.70), (1.40, 2.45, -.30), .0140, "body"),
        "basin": (stone, *F, .0150, "fountain"), "tile_b": (band, *F, .0120, "fountain"), "glaze_b": (band_art, *F, .0085, "fountain"), "fish": (fish, *X(out_(V(0, 1.28, 0)), .30, .40, .36), .0085, "fountain"), "water": (wets, *F, .0140, "fountain"), "falls": (falls, *FT, .0160, "fountain"),
        "drum": (drum, *M, .0125, "hammer"), "hoop": (hoops, *M, .0095, "hammer"), "tile_c": (face_t, *M, .0110, "hammer"), "glaze_c": (face_b, *M, .0080, "hammer"), "pipe": (pipe, *X(GRIP + HU * .40, .60, 1.40, .55), .0105, "hammer"), "wrap": (WRAP, *G, .0095, "hammer"),
        "rope": (belt, *W, .0110, "body"), "rope_b": (belt2, *W, .0110, "body"), "cloth": (flap, *A, .0120, "apron"), "crest": (crest, *A, .0085, "apron"), "trim": (trim, *A, .0090, "apron"), "wheel": (lambda p: valve(p, 0), *X(WC, .24, .24, .12), .0080, "valve"), "bolt": (lambda p: valve(p, 1), *X(WC, .14, .14, .12), .0080, "valve"),
        "moss": (moss, *F, .0170, "fountain"), "moss_b": (moss, (-1.20, 1.25, -1.35), (1.25, 2.35, .0), .0170, "body"), "vine": (vine, *F, .0100, "fountain"), "leaf": (leaf, *F, .0100, "fountain"), "petal": (petals, *X(LY, .32, .32, .32), .0080, "fountain"), "pollen": (pollen, *X(LY, .24, .24, .24), .0080, "fountain"), "pad": (pad, *X(LY, .34, .34, .34), .0095, "fountain")}
    P["moss"] = (lambda p: np.maximum(moss(p), stone(p) - .10), *P["moss"][1:]); P["moss_b"] = (lambda p: most(moss(p), .06 - stone(p)), *P["moss_b"][1:])
    look = dict(eye=(.215, 1.885, .108, .108), iris=((214, 96, 16), (255, 222, 84)), ink=(20, 32, 40), lid=((52, 116, 108, 255), .30), tilt=.034, mouth=(1., "none"), depth=(.90, 1.36))
    return B, P, (skull, (-.36, .36), (1.765, 2.005), look, "head", .012)

if __name__ == "__main__":
    import multiprocessing as mp, seaside
    B, P, F = build_()
    def one(k): f, lo, hi, h, _ = P[k]; m = mesh(f, lo, hi, h); return k, thin(f, m, .34) if len(m[2]) else print("nothing in", k)
    with mp.get_context("fork").Pool(4) as pool: ready = dict(pool.imap_unordered(one, P, 1))
    names = iter(P); seaside.mesh = lambda *a: None; seaside.thin = lambda *a: ready[next(names)]          # make() asks for the parts in this order
    make("basinback", B, P, F, warp=lambda v, part: v * SIZE)

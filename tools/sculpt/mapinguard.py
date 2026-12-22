"""Sculpts Mapinguard, the guardian of the mountain railway town: the Mapinguari of Brazilian folklore, a giant sloth with one eye, feet that point backwards and a mouth in its belly.
Here it is the railway's last stoker. When the engines went cold it swallowed their fire to keep the town warm, and it has been hungry ever since.
Writes godot/showcase/mapinguard.glb .
Usage: python tools/sculpt/mapinguard.py
"""
from ruined import rough
from seaside import *

xyz = lambda p: (p[..., 0], p[..., 1], p[..., 2])
most = lambda *d: np.maximum.reduce(d)
least = lambda *d: np.minimum.reduce(d)
every = lambda u, gap: ((u / gap + .5) % 1 - .5) * gap
def unit(*a): a = V(*a); return a / np.linalg.norm(a)
def balls(p, cs, r=None): return np.minimum.reduce([FAR(p)] + [L(p - V(*c[:3])) - (r or c[3]) for c in cs])

# ---- shaggy fur: two layers of pointed locks that overlap like shingles -------
def fur(u, y, wide=.33, high=.46, thick=.125):
    out = 0.
    for k in (0, 1):
        n = np.floor(u / wide + .5 * k); f = u / wide + .5 * k - n; j = .30 * np.sin(n * 2.4 + k * 1.7)
        t = ((y - .62 * high * np.abs(2 * f - 1) ** 1.2) / high + .5 * k + j) % 1; out = np.maximum(out, thick * (1 - t) * np.clip(t / .10, 0, 1) * (1 - .45 * np.abs(2 * f - 1) ** 2))
    return out
turn_ = lambda p, x=0., z=0., r=.85: np.arctan2(p[..., 0] - x, p[..., 2] - z) * r

# ---- the sloth -------------------------------------------------------------------
torso = lambda p: smin(ell(p, (0, 1.24, .02), (.96, .90, .82)), ell(p, (0, 1.98, -.18), (.90, .62, .68)), .35)
def mouth(p, g=0.): x, y, z = xyz(p); v = y - 1.13 - .26 * x * x; return (np.hypot(x / (.62 + g), v / (.335 + g)) - 1) * (.335 + g) * .85          # a wide grin across the belly
hollow = lambda p, g=0.: np.maximum(mouth(p, g), .12 - p[..., 2])
body = lambda p: smax(torso(p) - fur(turn_(p), p[..., 1]) * (mouth(p) > .10), -hollow(p, .02), .03)
throat = lambda p: np.maximum(np.maximum(np.abs(hollow(p, .03)) - .025, torso(p) + .01), .05 - p[..., 2])
def front(x, y, off=0.): return next((z for z in np.linspace(1.3, 0, 500) if torso(V(x, y, z)[None])[0] < off), .1)
skull = lambda p: smin(ell(p, (0, 2.46, .56), (.48, .46, .43)), ell(p, (0, 2.215, .86), (.235, .160, .190)), .14)
nape = lambda p: smin(skull(p), cap(p, (0, 2.25, .30), (0, 2.05, -.05), .44, .52), .18)
mask_at = lambda p: np.hypot(p[..., 0] / .37, (p[..., 1] - 2.40) / .33) - 1
head = lambda p: nape(p) - (hat_(p)[..., 1] < -.12) * fur(turn_(p, 0, .4, .5), p[..., 1], .22, .32, .085) * np.clip(np.maximum(mask_at(p) * 4 - .2, (.62 - p[..., 2]) * 4), 0, 1)
mask = paint(skull, lambda p: most(mask_at(p) * .33 + .018 * np.sin(np.arctan2(p[..., 0], p[..., 1] - 2.4) * 17), .62 - p[..., 2]), .016)
def stripes(p):                                    # the dark marks beside a sloth's eye; with one eye they meet
    x, y = np.abs(p[..., 0]), p[..., 1]; return most(np.abs(skull(p)) - .024, np.minimum(np.hypot(x / .300, (y - 2.520) / .290) - 1, np.maximum(np.abs(y - 2.50 + 1.0 * (x - .12) + 1.2 * (x - .12) ** 2) - .075 + .10 * (x - .15), np.abs(x - .20) - .165)) * .22, .5 - p[..., 2])
EYE, ER = V(0, 2.520, .800), .250                  # one real eyeball, with lids that slide over it
orb = lambda p: L(p - EYE) - ER
def eye_ring(r0, r1, out, up=0., side=0.): return lambda p: np.maximum(np.abs(orb(p)) - out, (lambda r: np.maximum(np.maximum(r - r1, r0 - r), .1 - (p[..., 2] - EYE[2])))(np.hypot(p[..., 0] - side, p[..., 1] - EYE[1] - up)))
iris, iris_b, iris_c, pupil = eye_ring(-1, .150, .008), eye_ring(-1, .130, .0125), eye_ring(-1, .112, .017, -.012), eye_ring(-1, .072, .0215)
def glint(p): return np.minimum(ell(p, (-.055, EYE[1] + .062, EYE[2] + .238), (.036, .042, .018)), ell(p, (.060, EYE[1] - .066, EYE[2] + .236), (.019, .021, .014)))
lid_up = lambda p: smax(np.abs(orb(p) - .024) - .020, (.150 - 1.3 * p[..., 0] ** 2 - (p[..., 1] - EYE[1])) * .9, .012); lid_low = lambda p: smax(np.abs(orb(p) - .022) - .018, ((p[..., 1] - EYE[1]) + .165 - 1.5 * p[..., 0] ** 2) * .9, .012)
lash = lambda p: np.maximum(np.abs(orb(p) - .030) - .024, np.maximum(np.abs(.150 - 1.3 * p[..., 0] ** 2 - (p[..., 1] - EYE[1])) - .0135, EYE[2] - .02 - p[..., 2]))
rim_low = lambda p: np.maximum(np.abs(orb(p) - .024) - .022, np.maximum(np.abs((p[..., 1] - EYE[1]) + .165 - 1.5 * p[..., 0] ** 2) - .0085, EYE[2] - .02 - p[..., 2]))
nose = lambda p: ell(p, (0, 2.245, 1.035), (.105, .070, .060))
grin = lambda p: np.maximum(np.abs(skull(p)) - .016, np.maximum(np.abs(p[..., 1] - 2.115 - .55 * p[..., 0] ** 2) - .011, np.maximum(np.abs(p[..., 0]) - .17, .7 - p[..., 2])))
# the right arm holds the shovel up; the left one hangs to the ground
AR = [(-.72, 2.02, -.05), (-1.34, 1.60, .06), (-1.30, 1.36, .62)]; AL = [(.72, 2.02, -.05), (1.36, 1.42, .02), (1.42, .72, .44)]
def limb(A, r):
    def f(p):
        a, b, c = map(lambda q: V(*q), A); d = smin(smin(cap(p, A[0], A[1], r[0], r[1]), cap(p, A[1], A[2], r[1], r[2]), .10), ell(p, A[2], (r[2] * 1.12,) * 3), .08); m = np.where(L(p - a) + L(p - b) < L(p - b) + L(p - c), 0, 1)
        return d - fur(turn_(p, *( (A[1][0] + A[2][0]) / 2, .2), .42), p[..., 1], .24, .38, .105)
    return f
arm_r, arm_l = limb(AR, (.34, .29, .22)), limb(AL, (.34, .30, .24))
def bend(A, side):                                 # the weights of an arm: the shoulder, then the elbow
    def f(v): d = unit(*(V(*A[2]) - V(*A[0]))); h = ss(-.14, .14, (v - V(*A[1])) @ d); return {"reach_" + side: 1 - h, "fore_" + side: h}
    return f
def hooks(p, sets):                                # great curved claws
    d = FAR(p)
    for pts, r in sets: d = np.minimum(d, rope(p, pts, [r, r * .95, r * .62, .006], .02, 6))
    return d
CL = [([(1.42 + x, .66, .60), (1.46 + 1.35 * x, .50, .86), (1.45 + 1.5 * x, .24, 1.00), (1.40 + 1.4 * x, .03, .93)], .080) for x in (-.16, .0, .16)]
CR = [([(-1.36, 1.38 + y, .60), (-1.46, 1.42 + y, .88), (-1.27, 1.43 + y, 1.02), (-1.06, 1.36 + y, .93)], .066) for y in (-.15, .0, .15)]
claws_l, claws_r = lambda p: hooks(p, CL), lambda p: hooks(p, CR)
legs = lambda p: (lambda q: smax(smin(cap(q, (.52, .72, -.02), (.62, .24, .02), .40, .27), ell(q, (.62, .13, -.10), (.27, .15, .36)), .10) - fur(turn_(q, .58, 0, .42), q[..., 1], .24, .34, .090), .015 - q[..., 1], .02))(sx(p))
TOES = [([(.62 + x, .15, -.36), (.63 + 1.4 * x, .19, -.58), (.63 + 1.6 * x, .12, -.78), (.63 + 1.6 * x, .015, -.86)], .068) for x in (-.15, .0, .15)]      # its feet point backwards
toes = lambda p: hooks(sx(p), TOES)

# ---- the furnace in its belly ------------------------------------------------------
rim = lambda p: smax(np.abs(mouth(p, .085)) - .070, np.abs(torso(p) - .035) - .080, .025)
RV = [(lambda x, y: (x, y, front(x, y, .125)))(.725 * np.sin(a), 1.13 + .440 * np.cos(a) + .26 * (.725 * np.sin(a)) ** 2) for a in np.arange(16) * np.pi / 8 + .2 if abs(np.sin(a)) < .86]
rivets = lambda p: balls(p, RV, .036)
TU = [(x, 1.13 + .26 * x * x + .355 * np.sqrt(1 - (x / .66) ** 2), h, r) for x, h, r in ((-.50, .17, .062), (-.31, .25, .082), (-.10, .20, .078), (.12, .27, .086), (.33, .20, .078), (.51, .17, .060))]
TD = [(x, 1.13 + .26 * x * x - .350 * np.sqrt(1 - (x / .66) ** 2), h, r) for x, h, r in ((-.41, .20, .072), (-.20, .17, .078), (.02, .23, .084), (.23, .17, .078), (.43, .21, .070))]
def teeth(p):
    d = FAR(p)
    for T, s in ((TU, -1), (TD, 1)):
        for x, y, h, r in T: z = front(x, y, .02); d = np.minimum(d, smax(rope(p, [(x, y - s * .05, z - .04), (x, y + s * h * .55, z + .015), (x * .98, y + s * h, z + .0)], [r, r * .86, r * .22], .02, 5), -FAR(p), .001))
    return d
rng = np.random.default_rng(5)
COAL = [(rng.uniform(-.44, .44), .90 + rng.uniform(-.04, .06), rng.uniform(.25, .72), rng.uniform(.07, .12)) for _ in range(40)]
def lump(p, cs):
    d = FAR(p)
    for i, (x, y, z, r) in enumerate(cs): q = p - V(x, y, z); a = i * 1.9; u, w = turn(q[..., 0], q[..., 2], a); v, w = turn(q[..., 1], w, a * .7); d = np.minimum(d, most(np.abs(u), np.abs(v), np.abs(w), (np.abs(u) + np.abs(v) + np.abs(w)) * .66) - r * .86)
    return d
coals = lambda p: np.maximum(lump(p, COAL), hollow(p, .0)); bed = lambda p: most(ell(p, (0, .86, .48), (.56, .12, .36)), hollow(p, .02))
def tongues(p, fs):                                # flames: fat drops that lean and end in a point
    d = FAR(p)
    for i, (x, y, z, h, r) in enumerate(fs): s = .10 * np.sin(i * 2.1); d = np.minimum(d, rope(p, [(x, y, z), (x + s, y + h * .35, z), (x - s * .6, y + h * .7, z), (x + s * .7, y + h, z)], [r * .8, r, r * .55, .006], .02, 5))
    return d
FIRE = [(-.40, .96, .55, .30, .075), (-.24, .93, .62, .46, .095), (-.05, .92, .58, .40, .090), (.13, .92, .64, .52, .100), (.30, .94, .58, .38, .085), (.43, .98, .52, .26, .065), (-.14, .95, .40, .50, .10), (.22, .95, .38, .48, .10)]
fire = lambda p: tongues(p, FIRE)
# its round iron door hangs open at the side
DC = V(1.13, 1.12, .92); DN = unit(.72, 0, .69); DU = unit(.69, 0, -.72)
def disc(p): q = p - DC; return q @ DU, q[..., 1], q @ DN
def door(p): u, v, w = disc(p); r = np.hypot(u, v); return least(smax(r - .34, np.abs(w) - .035, .015), smax(np.abs(r - .30) - .045, np.abs(w - .03) - .035, .012), smax(np.minimum(np.abs(u), np.abs(v)) - .03, most(r - .30, np.abs(w - .03) - .025), .01))
def hinge(p): u, v, w = disc(p); a = DC - DU * .33; return least(*[cap(p, tuple(a + V(0, y, 0)), (.76, 1.20 + y, .60), .038, .038) for y in (-.16, .16)], cap(p, tuple(a + V(0, -.24, 0)), tuple(a + V(0, .24, 0)), .040, .040))
def gold(p): u, v, w = disc(p); r = np.hypot(u, v); k = np.arctan2(u, v); return least(np.hypot(every(k, np.pi / 4) * r, np.hypot(r - .30, w - .065)) - .026, L(p - DC - DN * .08) - .060, *[cap(p, tuple(DC + DU * .17 + V(0, y, 0) + DN * .05), tuple(DC + DU * .17 + V(0, y * .8, 0) + DN * .14), .018, .018) for y in (-.09, .09)], cap(p, tuple(DC + DU * .17 + V(0, -.08, 0) + DN * .14), tuple(DC + DU * .17 + V(0, .08, 0) + DN * .14), .024, .024))

# ---- what a railwayman wears ---------------------------------------------------------
slit = lambda p: np.where(p[..., 2] > -.1, .40 + .55 * np.clip(1.55 - p[..., 1], 0, .45) + .02 * np.sin(p[..., 1] * 9) - np.abs(p[..., 0]), -9.)          # open in front, wide round the furnace
holes_ = lambda p: np.minimum(cap(p, AR[0], (-1.6, 1.85, .0), .36, .42), cap(p, AL[0], (1.6, 1.75, .0), .36, .42))
flare = lambda p: .10 * np.clip(1.05 - p[..., 1], 0, .5) * (1 + .8 * np.sin(turn_(p, r=1.) * 8))
wrap = lambda p, o: torso(p) - o - flare(p)
hem = lambda p: .62 + .025 * np.sin(turn_(p, r=1.) * 11) + .05 * np.maximum(0, np.sin(turn_(p, r=1.) * 5 + 1)) - p[..., 1]
cloth = lambda p: smax(most(np.abs(wrap(p, .095)) - .022, hem(p), slit(p) * .8), np.maximum(p[..., 1] - 2.36 + .10 * np.sin(turn_(p, r=1.) * 3) * (p[..., 2] < 0), -holes_(p)), .012)
piping = lambda p: np.maximum(np.abs(wrap(p, .100)) - .034, np.minimum(np.maximum(np.abs(slit(p) + .035) * .8 - .026, np.maximum(hem(p), p[..., 1] - 2.30)), np.minimum(np.maximum(np.abs(hem(p) + .10) - .020, slit(p)), np.maximum(np.maximum(np.abs(holes_(p) - .035) - .024, hem(p)), slit(p)))))
def crest(p):                                      # the railway's winged wheel, sewn large on the back
    x, y = np.abs(p[..., 0]), p[..., 1] - 1.52; r, a = np.hypot(x, y), np.arctan2(x, y); wheel = least(np.abs(r - .235) - .045, r - .075, np.maximum(np.abs(every(a, np.pi / 3)) * r - .026, r - .23)); wing = least(*[most(np.abs(y - .13 + .115 * i - .10 * (x - .3) ** 2) - .040, x - .74 + .13 * i, .28 - x) for i in range(3)]); return most(np.abs(wrap(p, .112)) - .022, np.minimum(wheel, wing), p[..., 2])
BT = [(s * x, y, front(x, y, .135 + .1 * max(0, 1.05 - y))) for s in (-1, 1) for x, y in ((.52, 1.72), (.62, 1.50), (.93, .86))]
buttons = lambda p: least(FAR(p), *[ell(p, c, (.058, .058, .040)) for c in BT])
def scarf(p):                                      # a red kerchief against the soot
    q = p - V(0, 2.08, .22); r = np.hypot(q[..., 0] * .92, q[..., 2]); d = smin(smax(np.hypot(r - .52, q[..., 1] + .16 * q[..., 2]) - .105 - .016 * np.sin(np.arctan2(q[..., 0], q[..., 2]) * 13 + q[..., 1] * 20), -FAR(p), .001), ell(p, (.10, 1.93, .80), (.10, .085, .08)), .04)
    for x, l, k in ((.02, .34, -.10), (.20, .28, .16)): u, v = p[..., 0] - x - k * (1.93 - p[..., 1]), 1.93 - p[..., 1]; d = np.minimum(d, smax(most(np.abs(u) - .035 - .30 * v, -v, v - l - .5 * np.abs(u)), np.abs(p[..., 2] - .86 - .08 * v - .015 * np.sin(u * 40)) - .022, .01))
    return d
CAP = (.01, 2.925, .47); hat_ = lambda p: tilt(p, CAP, -.10, -.06)
hat = lambda p: (lambda q: (lambda r, y: least(smax(r - .415, np.abs(y) - .15, .02), smax(np.hypot(q[..., 0], q[..., 2] - .03) - np.interp(y, [.10, .17, .28, .36], [.42, .54, .57, .47]).astype(np.float32), np.abs(y - .24) - .13, .05)))(np.hypot(q[..., 0], q[..., 2]), q[..., 1]))(hat_(p))
band = lambda p: (lambda q: np.maximum(np.abs(np.hypot(q[..., 0], q[..., 2]) - .425) - .020, np.abs(np.abs(q[..., 1] - .02) - .075) - .019))(hat_(p))
visor = lambda p: (lambda q: smax(np.maximum(np.hypot(q[..., 0], (q[..., 2] - .27) * .95) - .43, .405 - np.hypot(q[..., 0], q[..., 2])), np.maximum(np.abs(q[..., 1] + .085 + .22 * (q[..., 2] - .40) + .42 * q[..., 0] ** 2) - .026, .06 - q[..., 2]), .014))(hat_(p))
def badge(p):                                      # a winged wheel
    q = hat_(p); x, y, z = np.abs(q[..., 0]), q[..., 1] - .225, q[..., 2] - .585; r, a = np.hypot(x, y), np.arctan2(x, y); wheel = least(np.abs(r - .070) - .018, r - .024, np.maximum(np.abs(every(a, np.pi / 3)) * r - .009, r - .07)); wing = least(*[most(np.abs(y - .035 + .035 * i) - .014, x - .24 + .045 * i, .08 - x) for i in range(3)]); return np.maximum(np.minimum(wheel, wing), np.abs(z + .85 * x * x) - .045)
# a station watch pinned to the waistcoat; it stopped long ago
WC = V(-.71, 1.80, front(-.71, 1.80, .15)); WN = unit(-.52, .10, .85); WU = unit(.85, 0, .52)
def watch(p): q = p - WC; w = q @ WN; return np.sqrt(np.maximum((q * q).sum(-1) - w * w, 0)), w, q @ WU, q[..., 1]
case = lambda p: (lambda r, w, u, v: least(smax(np.abs(r - .145) - .022, np.abs(w - .02) - .045, .012), np.maximum(r - .14, np.abs(w) - .02), np.hypot(np.hypot(u, v - .205) - .038, w) - .014))(*watch(p))
dial = lambda p: (lambda r, w, u, v: np.maximum(r - .130, np.abs(w - .030) - .012))(*watch(p))
hands = lambda p: (lambda r, w, u, v: np.maximum(least(np.maximum(np.abs(every(np.arctan2(u, v), np.pi / 6)) * r - .007, np.abs(r - .108) - .014), np.maximum(np.abs(u) - .010, np.abs(v - .04) - .045), np.maximum(np.abs(v + .3 * u) - .011, np.abs(u - .03) - .035)), np.abs(w - .046) - .008))(*watch(p))

# ---- the coal shovel ------------------------------------------------------------------
SA, SB = V(-1.02, .52, .74), V(-1.62, 2.40, .70); SE = unit(-.62, .785, 0); SN = unit(.785, .62, 0); SC = SB + SE * .42
shaft = lambda p: np.minimum(cap(p, tuple(SA), tuple(SB + SE * .06), .046, .046), cap(p, tuple(SA - V(0, 0, .13)), tuple(SA + V(0, 0, .13)), .042, .042))
def blade(p):
    q = p - SC; e, n, z = q @ SE, q @ SN, q[..., 2]; wide = .27 - .10 * np.clip(-e - .20, 0, 1) * 3; lip = .10 * np.clip(np.abs(z) / .27, 0, 1.2) ** 4 + .10 * np.clip(-(e + .22) / .14, 0, 1.2) ** 2
    return smin(smax(np.maximum(np.abs(z) - wide - .02 * np.cos(e * 5), np.abs(e) - .40 + .35 * z * z), np.abs(n - lip) - .022, .012) * .8, cap(p, tuple(SB - SE * .12), tuple(SB + SE * .14), .068, .050), .03)
HEAP = [tuple(map(float, SC + SE * rng.uniform(-.22, .24) + V(0, 0, rng.uniform(-.17, .17)) + SN * rng.uniform(.06, .16))) + (rng.uniform(.06, .10),) for _ in range(16)]
heap = lambda p: lump(p, HEAP); glow_ = lambda p: (lambda q: np.sqrt((q @ SE / .29) ** 2 + (q[..., 2] / .20) ** 2 + ((q @ SN - .07) / .085) ** 2) * .08 - .08)(p - SC)
spark = lambda p: tongues(p, [(float(SC[0] + .06 + a), float(SC[1] + .10 + b), .70 + z, h, r) for a, b, z, h, r in ((-.12, .10, .02, .34, .075), (.06, -.02, .08, .44, .090), (.17, -.12, -.05, .28, .065), (-.02, .04, -.12, .36, .075))])

# ---- what grows on it, and the chimney --------------------------------------------------
KC, KT = V(-.36, 2.34, -.44), unit(-.12, .95, -.28)
def pipe(p): q = p - KC; y = q @ KT; return np.sqrt(np.maximum((q * q).sum(-1) - y * y, 0)), y
stack = lambda p: (lambda r, y: least(smax(np.abs(r - np.interp(y, [-.1, .55, .78, 1.00, 1.06], [.165, .150, .290, .235, .235]).astype(np.float32) + .03) - .030, np.abs(y - .46) - .56, .015), smax(r - .235, np.abs(y - .06) - .06, .02)))(*pipe(p))
hoop = lambda p: (lambda r, y: least(np.hypot(r - .155, y - .42) - .032, np.hypot(r - .245, y - 1.02) - .036, np.hypot(r - .285, y - .78) - .026))(*pipe(p))
TIP = KC + KT * 1.10
puff = lambda i: (lambda p: balls(p, [tuple(map(float, TIP + V(*d))) + (r,) for d, r in (((0, .05, 0), .17), ((.13, .02, .04), .12), ((-.13, .03, -.03), .13), ((.02, .14, .02), .12))]))
moss = lambda p: most(np.abs(torso(p) - .03 - fur(turn_(p), p[..., 1])) - .035, (np.sin(p[..., 0] * 5 + 1) * np.sin(p[..., 1] * 6 + 2) * .5 + .5 * np.sin(p[..., 0] * 11 + p[..., 1] * 7) - .25) * .06, 2.14 - p[..., 1] + .08 * np.sin(p[..., 0] * 8), p[..., 2] + .10 - .16 * np.sin(p[..., 0] * 9 + 1) - .06 * np.sin(p[..., 0] * 23))
twig = lambda p: (lambda p: least(rope(p, [(.50, 2.30, -.30), (.56, 2.62, -.34), (.50, 2.92, -.36), (.58, 3.16, -.36)], [.070, .050, .036, .012], .02, 5), rope(p, [(.54, 2.68, -.34), (.74, 2.84, -.28), (.86, 3.00, -.26)], [.036, .026, .012], .02, 4), rope(p, [(.52, 2.78, -.36), (.36, 2.94, -.44), (.30, 3.06, -.46)], [.030, .022, .012], .02, 4)))(p - V(.24, .05, 0))
def leaves(p):
    p = p - V(.24, .05, 0); d = FAR(p)
    for x, y, z, r in ((.60, 3.28, -.36, .30), (.90, 3.06, -.25, .22), (.28, 3.12, -.47, .21), (.58, 3.05, -.12, .18)): q = p - V(x, y, z); a = np.arctan2(q[..., 0], q[..., 2]); d = np.minimum(d, ell(q, (0, .02, 0), (r, r * .55, r)) - .022 * np.cos(a * 7 + x * 9) * np.clip(np.hypot(q[..., 0], q[..., 2]) / r, 0, 1))
    return (d - .02 * np.sin(p[..., 0] * 23) * np.sin(p[..., 2] * 21) * np.sin(p[..., 1] * 27)) * .8
SH = [(-.82, 2.40, .02, .13), (-.98, 2.26, .12, .095), (-.72, 2.47, -.16, .085)]
caps = lambda p: least(*[smax(ell(p, (x, y, z), (r, r * .72, r)), y - .01 - p[..., 1], .02) for x, y, z, r in SH]); stems = lambda p: least(*[cap(p, (x * .92, y - r * 1.5, z), (x, y, z), r * .36, r * .30) for x, y, z, r in SH])

def build_():
    at = lambda c: tuple(map(float, c)); B = [("root", None, (0, 0, 0)), ("body", 0, (0, .75, 0)), ("head", 1, (0, 2.10, .15)), ("reach_l", 1, AL[0]), ("fore_l", 3, AL[1]), ("reach_r", 1, AR[0]), ("fore_r", 5, AR[1]), ("door", 1, at(DC - DU * .33)), ("cap", 2, CAP), ("lid_a", 2, tuple(map(float, EYE))), ("lid_b", 2, tuple(map(float, EYE))), ("tree", 1, (.74, 2.30, -.30)), ("leg_l", 0, (.52, .78, 0)), ("leg_r", 0, (-.52, .78, 0)), ("flame", 1, (0, .90, .55)), ("scarf", 1, (.10, 1.95, .82))] + [(f"puff_{i}", 1, at(TIP)) for i in range(4)]
    T = ((-1.20, .22, -1.05), (1.20, 2.80, 1.10)); H = ((-.72, 1.60, -.65), (.72, 3.04, 1.10)); M = ((-.90, .60, .05), (.90, 1.75, 1.12)); D = ((.60, .70, .50), (1.45, 1.55, 1.30)); S = ((-2.35, 1.95, .30), (-1.35, 3.35, 1.10)); C = ((-.72, 2.50, -.20), (.72, 3.52, 1.45)); K = ((-.95, 2.15, -1.15), (.05, 3.55, -.05)); W = ((-1.0, 1.55, .3), (-.45, 2.10, 1.0))
    P = {"fur": (body, *T, .021, "body"), "fur_b": (head, *H, .016, "head"), "fur_c": (arm_r, (-1.80, 1.00, -.55), (-.35, 2.50, 1.00), .018, bend(AR, "r")), "fur_d": (arm_l, (.35, .35, -.55), (1.90, 2.50, .85), .018, bend(AL, "l")), "fur_e": (legs, (-1.10, -.01, -.60), (1.10, 1.25, .60), .018, "leg_"),
        "claw": (claws_l, (1.05, -.02, .45), (1.85, .85, 1.15), .012, "fore_l"), "claw_b": (claws_r, (-1.65, 1.05, .45), (-.90, 1.75, 1.15), .012, "fore_r"), "claw_c": (toes, (-1.0, -.02, -.92), (1.0, .32, -.25), .012, "leg_"),
        "mask": (mask, (-.45, 1.96, .55), (.45, 2.92, 1.10), .010, "head"), "stripe": (stripes, (-.45, 2.02, .50), (.45, 2.92, 1.08), .0095, "head"), **{k: (g, (-.29, 2.23, .80), (.29, 2.81, 1.09), .0075, "head") for k, g in (("iris", iris), ("iris_b", iris_b), ("iris_c", iris_c), ("pupil", pupil), ("glint", glint))}, "orb": (orb, (-.29, 2.23, .50), (.29, 2.81, 1.09), .0110, "head"), "lid": (lid_up, (-.33, 2.19, .46), (.33, 2.85, 1.12), .0100, "lid_a"), "lid_b": (lid_low, (-.33, 2.19, .46), (.33, 2.85, 1.12), .0100, "lid_b"),
        "lash": (lash, (-.33, 2.19, .46), (.33, 2.85, 1.12), .0070, "lid_a"), "lash_b": (rim_low, (-.33, 2.19, .46), (.33, 2.85, 1.12), .0070, "lid_b"), "nose": (nose, (-.14, 2.15, .92), (.14, 2.35, 1.13), .008, "head"), "grin": (grin, (-.20, 2.02, .75), (.20, 2.18, 1.10), .0065, "head"),
        "throat": (throat, *M, .018, "body"), "rim": (rim, *M, .0140, "body"), "rivet": (rivets, *M, .0110, "body"), "tooth": (teeth, *M, .0120, "body"), "coal": (coals, *M, .0130, "body"), "ember": (bed, *M, .0160, "body"), "blaze": (fire, *M, .0130, "flame"),
        "door": (door, *D, .0110, "door"), "hinge": (hinge, *D, .0110, "body"), "bolt": (gold, *D, .0085, "door"),
        "vest": (cloth, (-1.30, .42, -1.15), (1.30, 2.50, 1.15), .0150, "body"), "piping": (piping, (-1.32, .42, -1.18), (1.32, 2.50, 1.18), .0140, "body"), "crest": (crest, (-.95, 1.10, -1.20), (.95, 1.95, -.20), .0110, "body"), "button": (buttons, (-1.10, .80, .10), (1.10, 1.75, 1.05), .0110, "body"),
        "scarf": (scarf, (-.80, 1.45, -.50), (.80, 2.40, 1.10), .0130, "body"), "hat": (hat, *C, .0130, "cap"), "band": (band, *C, .0095, "cap"), "visor": (visor, *C, .0100, "cap"), "badge": (badge, *C, .0080, "cap"),
        "case": (case, *W, .0090, "body"), "dial": (dial, *W, .0080, "body"), "hand": (hands, *W, .0060, "body"),
        "shaft": (shaft, (-1.80, .40, .50), (-.90, 2.55, .95), .0120, "fore_r"), "blade": (blade, *S, .0130, "fore_r"), "coal_b": (heap, *S, .0120, "fore_r"), "ember_b": (glow_, *S, .0130, "fore_r"), "blaze_b": (spark, *S, .0130, "fore_r"),
        "stack": (stack, *K, .0140, "body"), "hoop": (hoop, *K, .0110, "body"), "moss": (moss, *T, .0190, "body"), "twig": (twig, (.30, 2.20, -.60), (1.25, 3.30, -.10), .0120, "tree"), "leaf": (leaves, (.15, 2.85, -.80), (1.50, 3.62, .20), .0140, "tree"), "shroom": (caps, (-1.15, 2.20, -.30), (-.60, 2.62, .30), .0100, "body"), "stem": (stems, (-1.15, 2.05, -.30), (-.55, 2.62, .30), .0100, "body"),
        **{f"smoke_{i}": (puff(i), tuple(TIP - V(.36, .20, .36)), tuple(TIP + V(.36, .36, .36)), .020, f"puff_{i}") for i in range(4)}}
    return B, P, None
if __name__ == "__main__":
    import multiprocessing as mp, seaside, sys
    B, P, F = build_(); only = sys.argv[1:]
    def one(k): f, lo, hi, h, _ = P[k]; return k, thin(f, mesh(f, lo, hi, h), .34)
    with mp.get_context("fork").Pool(4) as pool: ready = dict(pool.imap_unordered(one, P, 1))
    names = iter(P); seaside.mesh = lambda *a: None; seaside.thin = lambda *a: ready[next(names)]          # make() asks for the parts in this order
    make("mapinguard", B, P, F)

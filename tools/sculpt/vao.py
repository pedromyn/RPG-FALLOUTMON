"""Sculpts Vao, the second of the ten aspects (Yesod, the Foundation: what joins and carries across): a cat's head on a colossus that climbed out of the ground and tore a city in two with its hands.
It is a dead machine that goes on walking: its left half is bridge steel with the cat's own face, its right half is bone with the same face rotten, and a jagged rift of light runs between them. A broken bridge across its shoulders and threads of light hold the two together. When it opens, the halves part and the light between them shows.
Written in units of eleven metres, with the ground at 0; the body goes on below it. The scene scales it up. Writes godot/showcase/vao.glb, a skeleton with everything on it.
Usage: python tools/sculpt/vao.py      (needs numpy, scipy, pillow and fast-simplification)
"""
from facets import Facets
from mapinguard import fur, least, most, turn_, unit
from ruined import rough
from seaside import *

at = lambda c: tuple(map(float, c))
rng = np.random.default_rng(9)
mirror = lambda c: V(-c[0], c[1], c[2])
every_ = lambda u, gap: ((u / gap + .5) % 1 - .5) * gap

# ---- the head and its neck of fur, written at their own size and then set on the shoulders ------
HO, HN, HS = V(0, 2.35, 1.45), V(0, 2.62, .62), 1.55
to = lambda v: (np.asarray(v, np.float32) - HO) * HS + HN
neck = lambda p: cap(p, (0, 2.24, 1.20), (0, 2.70, 2.25), .66, .47)
bulk = neck
ruff = lambda p: fur(turn_(p, 0, 1.3, .8), p[..., 1] - .5 * p[..., 2], .30, .42, .10) * ss(1.0, 1.4, p[..., 2])
pelt = lambda p: smax(neck(p) - ruff(p), 1.16 + .5 * (2.3 - p[..., 1]) * .3 + 1.3 * np.abs(every_(np.arctan2(p[..., 0], p[..., 1] - 2.3), .42)) * .5 - p[..., 2], .02)
HD = V(0, 2.80, 2.52)
def skull(p):
    q = sx(p); d = smin(ell(p, HD, (.60, .47, .52)), ell(q, (.33, 2.62, 2.66), (.29, .24, .32)), .14)
    d = smin(d, cap(p, (0, 2.90, 2.72), (0, 2.68, 3.10), .19, .115), .14); d = smin(d, ell(q, (.105, 2.56, 3.03), (.165, .135, .20)), .08)
    d = smin(d, cap(q, (.09, 2.955, 2.975), (.47, 3.16, 2.72), .070, .045), .05); return smax(d, -ell(q, (.275, 2.845, 3.02), (.17, .125, .17)), .06)
def cheeks(p): return fur(turn_(p, 0, 2.35, .7), p[..., 1] + .25 * p[..., 2], .20, .30, .085) * ss(2.86, 2.60, p[..., 1]) * ss(2.92, 2.62, p[..., 2])
head = lambda p: skull(p) - cheeks(p)
jaw_ = lambda p: smin(ell(p, (0, 2.405, 2.80), (.215, .100, .32)), ell(p, (0, 2.40, 3.03), (.10, .080, .10)), .06)
muzzle = paint(skull, lambda p: most(ell(sx(p), (.10, 2.54, 3.08), (.21, .175, .26)) + rough(p, .008, .6), 2.86 - p[..., 2]), .014)
maw = lambda p: ell(p, (0, 2.47, 2.78), (.20, .075, .30))
nose = lambda p: smax(ell(p, (0, 2.665, 3.195), (.085, .055, .055)), -.60 * (p[..., 1] - 2.60) + np.abs(p[..., 0]) * .8 - .05, .02)
def fangs(p): q = sx(p); return least(cap(q, (.115, 2.50, 3.13), (.125, 2.27, 3.16), .034, .004), cap(q, (.050, 2.48, 3.17), (.052, 2.42, 3.185), .018, .004))
def teeth(p): q = sx(p); return least(cap(q, (.085, 2.42, 3.07), (.092, 2.56, 3.085), .026, .004), *[cap(q, (.14 + .012 * k, 2.44, 2.98 - .075 * k), (.142 + .012 * k, 2.52, 2.985 - .075 * k), .018, .004) for k in range(3)])
EAR = (.37, 3.10, 2.42)
def ear_(p, g=0., cut=True):
    q = tilt(sx(p), EAR, .10, .34); y = q[..., 1]; w = (.265 + g) * (1 - y / (.84 + g)); x = q[..., 0]
    d = smax(smax(np.abs(x) - w - .05 * np.sin(np.clip(y / .84, 0, 1) * np.pi), np.abs(q[..., 2] + .9 * x * x - .02) - .055 - .05 * np.clip(1 - y, 0, 1) - g, .04), -.16 - y, .03); return smax(d, -smax(smax(np.abs(x) - w + .055, .03 - q[..., 2] - .9 * x * x, .02), .02 - y, .02), .02) if cut else d
def bite(p): q = tilt(sx(p), EAR, .10, .34); return least(np.hypot(q[..., 0] - .235, q[..., 1] - .40) - .085, np.hypot(q[..., 0] - .20, q[..., 1] - .54) - .060, np.hypot(q[..., 0] + .19, q[..., 1] - .62) - .055) + .012 * np.sin(q[..., 1] * 60) + 9 * (p[..., 0] > 0)
ears = lambda p: smax(ear_(p), -bite(p), .012)
def ear_in(p): q = tilt(sx(p), EAR, .10, .34); return most(.012 - bite(p), np.maximum(np.abs(q[..., 2] + .9 * q[..., 0] ** 2 - .030) - .012, np.abs(q[..., 0]) - .265 * (1 - q[..., 1] / .84) + .045), -.02 - q[..., 1])
def tufts(p): q = tilt(sx(p), EAR, .10, .34); return least(*[rope(q, [(x, .02, .06), (x * .7 - .02, .22, .13), (x * .5 - .05, .40 + .3 * x, .12)], [.045, .032, .004], .01, 3) for x in (-.13, -.04, .06)])
worn_at = lambda p: most(np.hypot((p[..., 2] - 2.80) / .27, (p[..., 1] - 2.565 - .25 * (2.80 - p[..., 2])) / .155) * .16 - .16 + .018 * np.sin(p[..., 2] * 41) + .014 * np.sin(p[..., 1] * 57 + p[..., 2] * 23), p[..., 0] + .14)
worn = paint(head, worn_at, .013); worn_rim = paint(head, lambda p: np.abs(worn_at(p)) - .020, .020)
def on_skull(z, y): return next((V(x, y, z) for x in np.linspace(-.9, 0, 400) if head(V(x, y, z)[None])[0] < 0), V(-.3, y, z))
GT = [(on_skull(z, 2.565 + .25 * (2.80 - z) + .046 * k), k, z) for z in np.linspace(2.60, 2.98, 6) for k in (-1, 1)]
grin = lambda p: least(*[smax(cap(p, at(c + V(.012, .040 * k, 0)), at(c + V(-.004, -.040 * k, 0)), .036, .013), -.004 - k * (p[..., 1] - c[1] + .046 * k), .008) for c, k, _ in GT])
# the two halves of its head: a jagged line down the middle, original on the left, rotten on the right
zig = lambda p: p[..., 0] + .055 * (np.abs(every_(p[..., 1] * .8 - p[..., 2] * .8, .34)) / .085 - 1) + .016 * (np.abs(every_(p[..., 1] - p[..., 2] * .6, .13)) / .0325 - 1)
kept = lambda f: lambda p: np.maximum(f(p), .021 - zig(p)); dead = lambda f: lambda p: np.maximum(f(p), .021 + zig(p))
rift = lambda f: lambda p: most(f(p) + .016, -f(p) - .075, np.abs(zig(p)) - .034)
own = lambda f: lambda p: np.maximum(f(p), -p[..., 0]); other = lambda f: lambda p: np.maximum(f(p), p[..., 0])      # for what does not reach the middle
# eyes: long, slanted, with a slit
EC, EN = V(.275, 2.838, 2.835), unit(.40, .06, .91); ER = .185; ey = lambda p: sx(p) - EC
U0 = unit(*(V(0, 1, 0) - EN * EN[1])); S0 = np.cross(U0, EN); A0 = .30; EU = U0 * np.cos(A0) - S0 * np.sin(A0); ES = S0 * np.cos(A0) + U0 * np.sin(A0)       # the outer corners stand higher
orb = lambda p: L(ey(p)) - ER
def on_eye(shape, out): return lambda p: (lambda q: np.maximum(np.abs(L(q) - ER) - out, np.maximum(shape(q @ ES, q @ EU), -(q @ EN))))(ey(p))
lid = lambda p: (lambda q: smax(np.abs(L(q) - ER - .022) - .022, (.034 - 1.7 * (q @ ES) ** 2 + .38 * (q @ ES) - q @ EU) * .9, .012))(ey(p))
lid_b = lambda p: (lambda q: smax(np.abs(L(q) - ER - .018) - .018, (q @ EU + .080 - 2.0 * (q @ ES) ** 2) * .9, .012))(ey(p))
T3 = V(0, 3.085, 2.915)                             # a third eye, upright, that is only a line until it opens
def eye3(k, out): return paint(skull, lambda p: most((np.hypot(np.abs(p[..., 0]) + .20 * k, p[..., 1] - T3[1]) - .245 * k) if k > .4 else np.hypot(p[..., 0] / .30, p[..., 1] - T3[1]) - .115, 2.7 - p[..., 2]), out)
brow = lambda p: least(*[most(np.abs(skull(p)) - .012, np.abs(np.abs(p[..., 0]) - .10 * i - .9 * np.maximum(p[..., 1] - 3.06, 0) * (.25 * i) - .02) - .016, 3.10 + .035 * i - p[..., 1], p[..., 1] - 3.30, 2.3 - p[..., 2]) for i in (1, 2)])
bare_at = lambda p: most(np.hypot((p[..., 0] + .30) / .285, (p[..., 1] - 2.90 - .25 * (p[..., 0] + .30) * -1) / .225) * .22 - .22 + .020 * np.sin(p[..., 0] * 37 + p[..., 1] * 11) + .015 * np.sin(p[..., 1] * 61), 2.55 - p[..., 2], .07 + zig(p))
bare = paint(head, bare_at, .012); flesh = paint(head, lambda p: np.maximum(np.abs(bare_at(p)) - .024, .03 + zig(p)), .021)       # skin gone from around its dead eye: the skull shows
WH = [[(.18, 2.60, 3.06), (.55, 2.68 + .10 * k, 3.16 - .06 * k), (.95, 2.66 + .24 * k, 3.02 - .10 * k), (1.28, 2.52 + .36 * k, 2.80 - .12 * k)] for k in (-1, 0, 1)]

F = {}
def fa(b): return F.setdefault(b, Facets())
sag = lambda t: 4 * t * (1 - t)
hd = fa("head")
for q in WH:
    for s in (-1, 1): c = smooth([(s * x, y - (.22 * x * x if s < 0 else 0), z) for x, y, z in (q if s > 0 or q is WH[2] else q[:3])], 4); hd.tube("cable", c, np.linspace(.020, .007, len(c)), 5); hd.tube("spark", c[-3:], [.010, .020, .004], 5)
# a collar of cable, with a padlock where a cat has its bell, and the small ones that people left
CA, CB = V(0, 2.42, 1.70), unit(0, .43, .90); C1 = np.cross(V(1, 0, 0), CB)
def round_neck(a, out):
    d = V(1, 0, 0) * np.sin(a) + C1 * np.cos(a); lo, hi = .2, 1.6
    for _ in range(18): m = (lo + hi) / 2; lo, hi = (m, hi) if (bulk((CA + d * m)[None]) - ruff((CA + d * m)[None]))[0] < out else (lo, m)
    return CA + d * lo
ch = fa("collar"); neck_ring = [round_neck(a, .03) for a in np.linspace(0, 2 * np.pi, 41)[:-1]]
nr = np.array(neck_ring); nr = (np.roll(nr, 2, 0) + np.roll(nr, 1, 0) + nr + np.roll(nr, -1, 0) + np.roll(nr, -2, 0)) / 5; nr = nr + np.array([unit(*(x - CA)) for x in nr]) * .05
for o in (-.05, .05): ch.tube("cable", list(nr + CB * o) + [nr[0] + CB * o, nr[1] + CB * o], .050, 6)
low = nr[np.argmin(nr[:, 1])]
def lock(m, c, k, part, turn_a=0., lean=0.):
    with m.at(*c, turn=turn_a, lean=lean, size=k):
        m.box(part, -.5, .5, -1.25, -.35, -.20, .20); m.box("gold", -.56, .56, -1.31, -1.20, -.24, .24); m.box("gold", -.56, .56, -.43, -.32, -.24, .24); m.tube("iron", [(-.32, -.35, 0), (-.32, .05, 0), (-.22, .27, 0), (0, .36, 0), (.22, .27, 0), (.32, .05, 0), (.32, -.35, 0)], .085, 6)
        m.box("dark", -.07, .07, -1.02, -.80, .20, .22); m.box("dark", -.13, .13, -.83, -.63, .20, .22)
lock(fa("lock"), low + V(0, -.02, .07), .40, "gold_b", 0, -.12)
for i, a in enumerate(np.linspace(0, 2 * np.pi, 27)[:-1]):
    c = nr[int(a / (2 * np.pi) * 40) % 40]; d = c - CA
    if np.linalg.norm(c - low) < .24 or c[1] > 2.8: continue
    lock(ch, c + unit(*d) * .05 + V(0, -.03, 0), .105 + .03 * (i % 3), "lock_" + "abcd"[i % 4], np.arctan2(d[0], max(d[2], .05)), 0)


for s in (-1,):                                     # a bolt through its neck
    c = CA + V(s * .50, .02, .02); ch.tube("chrome", [c, c + V(s * .30, .03, 0)], .060, 8); ch.tube("steel", [c + V(s * .24, .024, 0), c + V(s * .36, .036, 0)], .105, 6); ch.tube("gold", [c + V(s * .07, .01, 0), c + V(s * .12, .012, 0)], .115, 12)
def staple(m, c, d, n, w=.060):
    c, d, n = V(*c), unit(*d), unit(*n); a, b = c - d * w, c + d * w; m.tube("chrome", [a - n * .02, a + n * .022, b + n * .022, b - n * .02], .0095, 5)
def seam(pts, side):                                # a cut that somebody closed with staples: pts are places before the head, pushed back on to it
    q = []
    for x, y in pts:
        z = next((z for z in np.linspace(3.4, 2.0, 700) if head(V(x, y, z)[None])[0] < 0), 2.4); q.append(V(x, y, z))
    hd.tube("stitch", smooth(q, 4), .0085, 5)
    for a, b in zip(q, q[1:]):
        c = (a + b) / 2; e = .004; nn = V(*[float(head((c + e * V(*k))[None])[0] - head((c - e * V(*k))[None])[0]) for k in ((1, 0, 0), (0, 1, 0), (0, 0, 1))]); staple(hd, c, np.cross(b - a, nn), nn)
seam([(-.13, 3.27), (-.19, 3.18), (-.22, 3.09), (-.27, 3.02)], -1); seam([(-.34, 2.70), (-.39, 2.63), (-.42, 2.55), (-.43, 2.46)], -1)

for y in (2.93, 3.02, 3.11, 3.20):                   # clamps that hold the two halves together
    z = next(z for z in np.linspace(3.4, 1.8, 900) if head(V(0, y, z)[None])[0] < 0); x = -float(zig(V(0, y, z)[None])[0]); staple(hd, V(x, y, z), (1, .15 * (-1) ** round(y * 11), 0), (0, .45, .9), .085)

# ---- arms and hands. Everything is written for the side where x is positive -----------------------
SH, EL, WR = V(1.62, 2.42, -.25), V(3.55, 3.35, -.95), V(2.80, 1.45, .20)
TH, HK = np.radians(48), 1.58                       # which way the fingers point, and how large the hand is
def hand(q): x, y, z = np.asarray(q, float) * HK; c, d = np.cos(TH), np.sin(TH); return V(WR[0] + x * c + z * d, y, WR[2] - x * d + z * c)
def in_hand(p): q = p - V(WR[0], 0, WR[2]); c, d = np.cos(TH), np.sin(TH); return np.stack([q[..., 0] * c - q[..., 2] * d, q[..., 1], q[..., 0] * d + q[..., 2] * c], -1) / HK
FG = [[(x, .86, .92), (x * 1.22, 1.00 - .10 * abs(i - 1.4), 1.52 + l), (x * 1.38, .56, 2.02 + l * 1.5), (x * 1.45, -.10, 2.16 + l * 1.7)] for i, (x, l) in enumerate(((-.66, .02), (-.22, .14), (.22, .10), (.64, -.10)))] + [[(-.66, .74, .30), (-1.14, .74, .72), (-1.40, .40, 1.12), (-1.46, -.10, 1.28)]]
FR = (.150, .160, .155, .135, .165)

# ---- the bone half (written for positive x and mirrored) ----------------------------------------------
def bone(p, a, b, r, k0=1.5, k1=1.4):
    a, b = V(*a), V(*b); d = unit(*(b - a)); s = unit(*np.cross(d, V(.1, .2, 1))); j = r * .55
    return smin(cap(p, at(a), at(b), r * .92, r * .82), least(L(p - a - s * j) - r * k0 * .72, L(p - a + s * j) - r * k0 * .72, L(p - b - s * j) - r * k1 * .70, L(p - b + s * j) - r * k1 * .70), r * .7) - rough(p, r * .035, .5)
RIB = []
for i in range(7):
    y = 2.45 - i * .36; w = (1.02, 1.28, 1.40, 1.42, 1.34, 1.18, .95)[i]; RIB.append([(.10, y + .12, -1.02), (w * .62, y + .14, -1.05), (w, y, -.35), (w * .96, y - .20, .35), (w * .55, y - .36, .88), (.16 if i < 5 else w * .4, y - .42, .98 if i < 5 else .85)])
ribs = lambda p: least(*[rope(p, q, [.13, .125, .120, .115, .10, .085], .02, 5) for q in RIB])
breast = lambda p: smin(cap(p, (.10, 2.12, .98), (.07, .58, .98), .15, .09), ell(p, (.10, 2.16, .96), (.24, .16, .10)), .06) - rough(p, .012, .5)
clav = lambda p: rope(p, [(.12, 2.22, .92), (.70, 2.42, .80), (1.25, 2.44, .35), (1.55, 2.62, -.10)], [.13, .10, .10, .15], .04, 5)
def blade(p): q = tilt(p, (1.10, 2.05, -1.02), .12, -.35); return smin(smax(np.maximum(np.abs(q[..., 0]) - .50 * np.clip(.75 + .45 * q[..., 1], .05, 1.), np.abs(q[..., 1]) - .72), np.abs(q[..., 2] - .12 * q[..., 0] ** 2) - .055, .05), cap(p, (.72, 2.42, -1.12), (1.62, 2.62, -.62), .085, .13), .08) - rough(p, .012, .5)
HORN = [[(1.50, 2.70, -.55), (1.62, 3.40, -.90), (1.62, 4.20, -1.02), (1.50, 5.00, -.92)], [(1.72, 2.62, -.15), (2.02, 3.10, -.35), (2.16, 3.65, -.45), (2.10, 4.15, -.38)], [(1.30, 2.60, -.80), (1.18, 3.10, -1.22), (1.05, 3.62, -1.42), (.95, 4.00, -1.42)]]
horns = lambda p: least(*[rope(p, q, [r, r * .85, r * .6, .01], .02, 7) for q, r in zip(HORN, (.21, .16, .14))]) - rough(p, .012, .4)
upper = lambda p: bone(p, SH, EL, .215, 1.75, 1.55)
lower_ = lambda p: least(bone(p, EL + V(.06, 0, .14), WR + V(.12, .02, .06), .150, 1.5, 1.5), bone(p, EL + V(-.04, .16, -.12), WR + V(-.16, .10, -.04), .115, 1.9, 1.3))
def palm(p):
    q = in_hand(p); d = least(*[bone(q, (x * .5, .90, .16), k, .100, 1.3, 1.6) for x, k in ((q_[0][0], q_[0]) for q_ in FG[:4])]) * HK; w = least(*[ell(q, (x, y, z), (.15, .13, .14)) for x, y, z in ((-.34, .92, .06), (-.10, .97, .02), (.14, .96, .03), (.35, .90, .08), (-.22, .84, -.10), (.08, .86, -.12))]) * HK
    return np.minimum(d, np.minimum(w, bone(q, (-.34, .82, .06), FG[4][0], .11, 1.2, 1.5) * HK))
def digit(i, j): a, b = FG[i][j], FG[i][j + 1]; r = FR[i] * (1.0, .88, .72)[j]; return (lambda p: bone(in_hand(p), a, b, r * .80, 1.65, 1.45) * HK) if j < 2 else (lambda p: rope(in_hand(p), [a, (a[0] * 1.02, a[1] * .62, a[2] + .17), b], [r * 1.25, r * .92, .015], .02, 5) * HK)
VERT = [(y, -1.05 - .10 * np.cos((y - 1.2) * .8)) for y in np.arange(2.62, -4.6, -.34)]
vert = lambda p: least(*[smin(smin(cap(p, (0, y - .10, z), (0, y + .10, z), .19), cap(sx(p), (.05, y, z - .05), (.40, y + .05, z - .16), .075, .04), .05), cap(p, (0, y, z - .10), (0, y - .10, z - .50), .085, .02), .05) for y, z in VERT]) - rough(p, .010, .5)
cracks = lambda f, seed: paint(f, lambda p: most(np.abs(every_(p[..., 1] * 1.3 + p[..., 0] * .9 + .13 * np.sin(p[..., 2] * 6 + seed) + .06 * np.sin(p[..., 0] * 17), .62)) - .016, np.sin(p[..., 0] * 2.9 + p[..., 2] * 3.7 + seed) * .2 - .02), .014)

# ---- what rots on it: skin with holes in it, dark sinews, and slime that drips --------------------------
holes_ = lambda p, seed: np.sin(p[..., 0] * 3.9 + seed) * np.sin(p[..., 1] * 3.3 + seed * 1.7) + np.sin(p[..., 2] * 4.3 - seed) * np.cos(p[..., 1] * 5.1 + p[..., 0] * 2.0) * .8 + .18 * np.sin(p[..., 0] * 19 + p[..., 2] * 13) + .14 * np.sin(p[..., 1] * 27)
def skin(f, seed, less, th=.030): return lambda p: smax(np.abs(f(p) + .020 * np.sin(p[..., 1] * 15 + 3 * np.sin(p[..., 0] * 4 + seed))) - th, (less - holes_(p, seed)) * .085, .02)
arm_skin = skin(lambda p: cap(p, at(SH + (EL - SH) * .06), at(SH + (EL - SH) * .88), .40, .30), 1.3, .12)
fore_skin = skin(lambda p: cap(p, at(EL + (WR - EL) * .10), at(EL + (WR - EL) * .86), .36, .30), 4.1, .10)
hand_skin = skin(lambda p: ell(in_hand(p), (0, .88, .46), (.86, .26, .66)) * HK, 2.2, .0)
chest_ = lambda p: ell(p, (0, 1.42, -.06), (1.53, 1.42, 1.18))
chest_skin = lambda p: np.maximum(skin(chest_, 5.2, .10, .034)(p), .10 - p[..., 0])
finger_skin = lambda i, j, seed: skin(lambda p: cap(in_hand(p), FG[i][j], FG[i][j + 1], FR[i] * 1.16, FR[i] * 1.02) * HK, seed, .15, .026)
def cords(a, b, n, r, seed):
    g = np.random.default_rng(seed); a, b = V(*a), V(*b); u = unit(*np.cross(b - a, V(.2, .3, 1))); w = unit(*np.cross(b - a, u)); q = []
    for i in range(n): t = i * 2 * np.pi / n + g.normal(0, .2); o = u * np.cos(t) + w * np.sin(t); q.append([at(a + o * r * .6), at(a + (b - a) * .3 + o * r * g.uniform(.9, 1.4)), at(a + (b - a) * .62 + o * r * g.uniform(.8, 1.2)), at(b + o * r * .45)])
    return lambda p: least(*[rope(p, c, [.045, .085, .070, .030], .02, 5) for c in q])
def drips(pts): return lambda p: least(*[rope(p, [(x, y + .05, z), (x, y - l * .35, z), (x, y - l * .8, z), (x, y - l, z)], [r * 1.9, r * .8, r * .55, r * 1.25], .03, 4) for x, y, z, l, r in pts])
g_ = np.random.default_rng(12)
D_JAW = [(-.10, 2.34, 3.02, .30, .020), (-.04, 2.33, 3.06, .46, .024), (-.20, 2.37, 2.80, .24, .016), (-.17, 2.36, 2.88, .36, .018)]
D_CHEST = [(x, y, z, l, .045) for x, y, z, l in ((-.55, .35, .82, .9), (-.90, .75, .62, .7), (-.30, .10, .80, 1.3), (-1.15, .55, .05, .8), (-.70, .02, .30, 1.1))]
D_EL = [(*(EL + V(x, -.30, z)), l, .042) for x, z, l in ((.05, .15, .9), (-.15, -.10, .6), (.20, -.15, 1.2))]
D_HAND = [(*hand((x, .72, z)), l, .045) for x, z, l in ((-.42, .55, .62), (.10, .80, .85), (.46, .40, .55), (-.05, .25, .75), (.62, 1.05, .6))]

# ---- the steel half ---------------------------------------------------------------------------------------
class along:
    """Things written with y from a to b and z towards `front`."""
    def __init__(s, m, a, b, front=(0, 0, 1)): s.m, s.a = m, np.array(a, float); s.y = np.array(b, float) - s.a; s.n = np.linalg.norm(s.y); s.y /= s.n; f = np.array(front, float); f -= s.y * (f @ s.y); s.z = f / np.linalg.norm(f); s.x = np.cross(s.y, s.z)
    def __enter__(s): T = np.eye(4); T[:3, :3] = np.stack([s.x, s.y, s.z], 1); T[:3, 3] = s.a; s.m.M.append(T @ np.eye(4)) if len(s.m.M) == 1 else s.m.M.append(s.m.M[-1] @ T); return s.n
    def __exit__(s, *_): s.m.M.pop()
def tapered(m, part, w0, d0, w1, d1, y0, y1, bev=.18):     # a block with cut corners
    ring = lambda w, d, y: [(x * w, y, z * d) for x, z in ((-1 + bev, 1), (1 - bev, 1), (1, 1 - bev), (1, -1 + bev), (1 - bev, -1), (-1 + bev, -1), (-1, -1 + bev), (-1, 1 - bev))]
    A_, B_ = ring(w0, d0, y0), ring(w1, d1, y1)
    for i in range(8): j = (i + 1) % 8; c = np.mean([A_[i], A_[j]], 0); m.face(part, A_[i], A_[j], B_[j], B_[i], out=(c[0], 0, c[2]))
    m.face(part, *A_, out=(0, -1 if y1 > y0 else 1, 0)); m.face(part, *B_, out=(0, 1 if y1 > y0 else -1, 0))
def axle(m, part, c, d, r, w, n=16):
    with along(m, V(*c) - unit(*d) * w, V(*c) + unit(*d) * w, (0, .3, 1) if abs(d[1]) < .9 else (0, 0, 1)) as l: m.turned(part, [(0, 0), (r * .86, 0), (r, l * .10), (r, l * .90), (r * .86, l), (0, l)], n)
def drum(m, c, d, r, w):                            # a joint: a wheel with a hub, bolts and a lit ring
    axle(m, "iron", c, d, r * .92, w); axle(m, "steel", c, d, r, w * .72, 20); axle(m, "gold", c, d, r * .42, w * 1.16, 12); axle(m, "glow", c, d, r * .60, w * 1.03, 20)
    with along(m, V(*c) - unit(*d) * w, V(*c) + unit(*d) * w, (0, .3, 1)) as l:
        for a in np.arange(8) * np.pi / 4: m.box("gold", r * .76 * np.sin(a) - .035, r * .76 * np.sin(a) + .035, -.03, l + .03, r * .76 * np.cos(a) - .035, r * .76 * np.cos(a) + .035)
def piston(m, a, b, r):
    a, b = V(*a), V(*b); c = a + (b - a) * .56; m.tube("iron", [a, c], r, 8); m.tube("gold", [c - (c - a) * .06, c], r * 1.18, 8); m.tube("chrome", [c, b], r * .58, 8)
ch = fa("steel")
def shell(a, y, out=0.): k = (y - .1) / 2.4; w = 1.44 - .42 * (1 - np.sin(np.clip(k, 0, 1) * np.pi * .62 + .35)) ** 1.0 - .05; return V((w + out) * np.sin(a), y, -.05 + (1.02 + out) * np.cos(a) * (1 if np.cos(a) > 0 else 1.05))
def plate(m, part, a0, a1, y0, y1, out=.0, th=.10, g=.018):
    n = 3; A_ = np.linspace(a0 + g, a1 - g, n + 1); f = lambda a, y, o: shell(a, y, out + o); b = .045
    for i in range(n):
        u0, u1 = A_[i], A_[i + 1]; m.face(part, f(u0, y0 + b, th), f(u1, y0 + b, th), f(u1, y1 - b, th), f(u0, y1 - b, th), out=f((u0 + u1) / 2, 0, 1) * V(1, 0, 1)); m.face(part, f(u0, y1 - b, th), f(u1, y1 - b, th), f(u1, y1, 0), f(u0, y1, 0), out=(0, 1, 0)); m.face(part, f(u0, y0 + b, th), f(u1, y0 + b, th), f(u1, y0, 0), f(u0, y0, 0), out=(0, -1, 0))
    for a, sgn in ((A_[0], -1), (A_[-1], 1)): m.face(part, f(a, y0, 0), f(a, y0 + b, th), f(a, y1 - b, th), f(a, y1, 0), out=V(np.cos(a), 0, -np.sin(a)) * sgn)
    for a in (A_[0] + .06, A_[-1] - .06):
        for y in (y0 + .09, y1 - .09): c = f(a, y, th); axle(m, "gold", c, unit(np.sin(a), 0, np.cos(a)), .030, .022, 6)
YS = [2.52, 2.06, 1.62, 1.20, .80, .42, .06]; AS = [.10, .62, 1.16, 1.75, 2.36, 3.02]
for i in range(6):
    for j in range(5):
        if (i, j) in ((1, 0), (2, 0), (3, 1), (4, 0), (5, 3)): continue      # missing plates show the works inside
        plate(ch, "steel" if (i + j) % 3 else "plate", AS[j] + .05 * (i % 2), AS[j + 1] + .05 * (i % 2) * (j < 4), YS[i + 1], YS[i], .02 * ((i + j) % 2))
for y in YS: ch.tube("iron", [shell(a, y, -.06) for a in np.linspace(.08, 3.05, 18)], .055, 6)
for a in AS[1:-1]: ch.tube("iron", [shell(a, y, -.08) for y in YS], .045, 5)
for k in range(5): ch.box("glow", .16 + .0 * k, .62 - .03 * k, 1.66 + .076 * k, 1.70 + .076 * k, .86, .90)       # a grille where a plate is missing
for x, z, r in ((.30, .55, .10), (.55, .62, .07), (.80, .40, .12)): ch.tube("cable", smooth([(x, 2.5, z * .8), (x * 1.1, 1.7, z), (x * .9, .9, z * .9), (x * .5, .1, z * .4), (x * .4, -1.6, -.5), (x * .8, -4.4, -.7)], 5), r, 7)
for k in range(6): x, z = .16 + .10 * (k % 3), -1.0 + .16 * (k // 3); ch.tube(("cable", "steel_b")[k % 2], smooth([(x, .4, z), (x + .15, -1.2, z + .1), (x - .02, -2.8, z), (x + .12, -4.6, z)], 5), .07, 6)
# shoulder, arm and hand of steel
drum(ch, SH, (.35, .1, 1), .62, .52)
with along(ch, SH + V(.02, .10, 0), SH + V(.12, 1.0, 0), (0, 0, 1)): tapered(ch, "plate", .66, .74, .40, .50, .34, .66); tapered(ch, "steel", .74, .82, .70, .78, .20, .36)
U = fa("arm_l")
with along(U, SH, EL, (0, 1, 0)) as l:
    tapered(U, "steel", .30, .30, .36, .38, .46, l - .44); tapered(U, "plate", .36, .20, .42, .24, .62, l - .62); [U.box("steel_b", -.40, .40, y, y + .06, -.40, .40) for y in (.52, l - .52)]
    for x in (-.34, .34): piston(U, (x, .30, -.30), (x * .9, l - .20, -.34), .085)
D = fa("fore_l"); drum(D, EL, (.45, .1, 1), .52, .44)
with along(D, EL, WR, (.6, 0, .8)) as l:
    tapered(D, "plate", .34, .34, .52, .50, .40, l * .56); tapered(D, "steel", .52, .50, .40, .38, l * .56, l - .22); D.box("steel_b", -.56, .56, l * .53, l * .59, -.54, .54); D.box("glow", -.20, .20, l * .62, l * .66, -.50, .50); D.box("glow", -.18, .18, l * .69, l * .73, -.48, .48)
    for x in (-.46, .46): piston(D, (x, .10, .22), (x * .82, l - .06, .18), .080); piston(D, (x, .10, -.22), (x * .82, l - .06, -.18), .080)
def palm_steel(m):
    q = lambda *c: at(hand(c)); d = hand((0, 0, 1)) - hand((0, 0, 0))
    with along(m, hand((0, .86, -.05)), hand((0, .86, .95)), (0, 1, 0)) as l:
        tapered(m, "steel", .52 * HK, .26 * HK, .86 * HK, .24 * HK, .05, l * .90); tapered(m, "plate", .34 * HK, .20 * HK, .58 * HK, .20 * HK, .16, l * .74) if False else None
        m.turned("iron", [(.30, -.16), (.42, -.10), (.42, .06), (.30, .12)], 14)
    with along(m, hand((0, 1.10, .45)), hand((0, 1.60, .45)), d): m.turned("gold", [(.52, -.04), (.56, .02), (.50, .10), (.40, .12)], 20); m.turned("iron", [(.44, .10), (.40, .14), (0, .15)], 20)
H = fa("hand_l"); palm_steel(H)
lat = hand((1, 0, 0)) - hand((0, 0, 0))
for i, J in enumerate(FG):
    P3 = [hand(c) for c in J]; r = FR[i] * HK; side = lat if i < 4 else unit(*np.cross(P3[1] - P3[0], V(0, 1, .2)))
    for j in range(3):
        m = fa(f"f{i}{'abc'[j]}_l"); a, b = P3[j], P3[j + 1]; up = np.cross(b - a, side); up = up if up[1] > 0 or up @ (hand((0, 0, 1)) - hand((0, 0, 0))) > 0 else -up; k = (1., .90, .80)[j]
        axle(m, "iron", a, side, r * 1.02 * k, r * 1.05 * k, 14); axle(m, "gold", a, side, r * .50 * k, r * 1.22 * k, 10)
        with along(m, a, b, up) as l:
            if j < 2:
                tapered(m, "steel", r * 1.02 * k, r * .92 * k, r * .90 * k, r * .80 * k, r * .62, l - r * .62); tapered(m, "plate", r * .72 * k, r * .40, r * .62 * k, r * .36, r * .9, l - r * .9) if False else None
                m.box("steel_b", -r * 1.08 * k, r * 1.08 * k, l * .42, l * .50, -r * .97 * k, r * .97 * k); m.box("glow", -r * .5, r * .5, l * .54, l * .58, r * .5, r * .93 * k)
            else: tapered(m, "steel", r * .86, r * .80, r * .74, r * .66, r * .45, l * .42); tapered(m, "chrome", r * .62, r * .56, r * .05, r * .05, l * .38, l)

def brace(key, a, b, k, r, w=.16):
    m = fa(key); a, b = M0(a), M0(b)
    with along(m, a + (b - a) * k, b, (0, .2, 1)):
        for y in (0, w): m.turned("steel", [(r * .86, y), (r, y), (r, y + .07), (r * .86, y + .07)], 14)
        for t in np.arange(6) * np.pi / 3: m.box("chrome", r * np.sin(t) - .035, r * np.sin(t) + .035, -.02, w + .09, r * np.cos(t) - .035, r * np.cos(t) + .035)
M0 = lambda c: V(-c[0], c[1], c[2])
brace("arm_r", SH, EL, .36, .30); brace("arm_r", SH, EL, .60, .28); brace("fore_r", EL, WR, .34, .36); brace("fore_r", EL, WR, .66, .33)
for x in (-.42, .42): piston(fa("fore_r"), M0(EL + V(x * .7, -.05, .30)), M0(WR + V(x * .7, .28, .10)), .070)
drum(fa("fore_r"), M0(EL + V(0, 0, .02)), (-.45, .1, 1), .36, .36)

# ---- the bridge across its shoulders ---------------------------------------------------------------------------
BZ, BY, TX = -1.22, 3.22, 1.50
across = lambda x: np.clip((x + .75) / 1.5, 0, 1)      # 1 goes with the steel half, 0 with the half of bone
def pylon(m):
    for s in (-1, 1):
        z = BZ + s * .34
        with m.at(TX, 0, z): m.box("steel", -.105, .105, 2.45, 5.05, -.085, .085); m.box("steel_b", -.14, .14, 2.45, BY + .14, -.115, .115); [m.box("steel_b", -.125, .125, y, y + .035, -.10, .10) for y in np.arange(BY + .4, 5., .36)]; m.box("gold", -.13, .13, 5.05, 5.10, -.105, .105); m.box("glow", -.109, .109, 4.72, 4.92, -.03, .03)
        with m.at(TX, 5.10, z): m.turned("gold", [(.10, 0), (.105, .05), (.05, .10), (.085, .17), (.075, .25), (.02, .34), (.0, .52)], 10)
    for y in (3.85, 4.80): m.box("steel", TX - .06, TX + .06, y, y + .12, BZ - .34, BZ + .34)
    for a in (-1, 1): m.tube("steel_b", [(TX, 3.98, BZ + a * .27), (TX, 4.80, BZ - a * .27)], .028, 4)
pylon(ch)
def slab(m, x0, x1):
    m.box("steel", x0, x1, BY - .085, BY, BZ - .32, BZ + .32); m.box("road", x0, x1, BY, BY + .018, BZ - .25, BZ + .25); n = max(1, round((x1 - x0) / .16))
    for i in range(n): a = x0 + (x1 - x0) * (i + .25) / n; m.box("line", a, a + (x1 - x0) / n * .5, BY + .018, BY + .024, BZ - .010, BZ + .010)
    for s in (-1, 1):
        for h in (.05, .115): m.box("steel_b", x0, x1, BY + h, BY + h + .014, BZ + s * .31 - .008, BZ + s * .31 + .008)
        for i in range(n * 2): a = x0 + (x1 - x0) * (i + .5) / n / 2; m.box("steel_b", a - .007, a + .007, BY, BY + .12, BZ + s * .31 - .007, BZ + s * .31 + .007)
        m.tube("steel_b", [(x0, BY - .10, BZ + s * .30), ((x0 + x1) / 2, BY - .19, BZ + s * .16), (x1, BY - .10, BZ + s * .30)], .018, 4)
slab(ch, .78, 2.0); slab(fa("bone"), -1.75, -.78); NS = 8
for i in range(NS): a, b = -.75 + 1.5 * i / NS, -.75 + 1.5 * (i + 1) / NS; slab(fa(round((i + .5) / NS, 3)), a + .014, b - .014)
wire = fa("span"); TR = V(-1.62, 4.30, -1.02)
cy = lambda k: TR[1] + (5.02 - TR[1]) * k - 1.12 * sag(k)
for s in (-1, 1):
    wire.tube("cable", [(TR[0] + (TX - TR[0]) * k, cy(k), BZ + s * .33 * (.3 + .7 * k)) for k in np.linspace(0, 1, 31)], .036, 6)
    for k in np.linspace(.06, .94, 17): x = TR[0] + (TX - TR[0]) * k; wire.tube("cable", [(x, BY + .02, BZ + s * .31), (x, cy(k), BZ + s * .33 * (.3 + .7 * k))], .009, 4)
def stay(key, a, b, n=13, r=.030): fa(key).tube("cable", [V(*a) + (V(*b) - V(*a)) * k - V(0, .16 * sag(k), 0) for k in np.linspace(0, 1, n)], r, 5)
for s in (-1, 1): stay("stay_l", (TX, 5.0, BZ + s * .34), EL + V(.05, .48, s * .28)); stay("stay_r", (TR[0], TR[1], BZ + s * .1), mirror(EL) + V(0, .30, s * .16))

# ---- threads of light: sinews at the bone's joints, seams across the chest, and what they all lead to ------------------
def strands(key, a, b, n, spread, r=.014):
    a, b = V(*a), V(*b)
    for i in range(n):
        o, q = rng.normal(0, spread, 3), rng.normal(0, spread, 3); fa(key).tube("thread", smooth([a + o, (a + b) / 2 + (o + q) * .8, b + q], 4), r * rng.uniform(.7, 1.4), 4)
M_ = mirror
strands("half_arm", M_(SH) + V(.35, -.2, 0), M_(SH + (EL - SH) * .30), 9, .13); strands("arm_fore", M_(SH + (EL - SH) * .76), M_(EL + (WR - EL) * .26), 9, .12); strands("fore_hand", M_(EL + (WR - EL) * .80), M_(hand((0, .88, .28))), 10, .13)
for i, J in enumerate(FG):
    for j in (0, 1): a, b, c = (V(*x) for x in ((FG[i][0][0] * .8, .88, .7) if j == 0 and i < 4 else J[max(j - 1, 0)], J[j], J[j + 1])); strands(f"f{i}{'ab'[j]}_link", M_(hand(b + (a - b) * .35)), M_(hand(b + (c - b) * .35)), 3, .07)
for i, q in enumerate(RIB): fa("span").tube("thread", smooth([M_(V(*q[-1])), (0, q[-1][1] + .02, 1.10), shell(.14, q[-1][1] + .05, .03)], 5), .020, 4); fa("span").tube("thread", smooth([M_(V(*q[-2])), (0, q[-1][1] - .1, 1.02), shell(.18, q[-1][1] + .16, .0)], 5), .012, 4)
strands("bone", (-.12, .2, -1.0), (-.30, -4.4, -.9), 9, .16, .018)
heart = lambda p: ell(p, (0, 1.35, -.10), (.72, .92, .55)) - .04 * np.sin(p[..., 1] * 9) * np.sin(p[..., 0] * 8)
K = V(0, 1.42, 1.42)                                # the core, in two rings that hold each other: one of steel, one of bone
core = lambda p: L(p - K) - .40
slit = lambda p: smax(np.abs(L(p - K) - .405) - .012, np.hypot((p[..., 0] - K[0]) / .06, (p[..., 1] - K[1]) / .25) * .06 - .06 + 9 * (p[..., 2] < K[2]), .004)
RR = .84; ring_a = lambda p: (lambda q: np.maximum(np.abs(np.hypot(q[..., 0], q[..., 1]) - RR) - .060, np.abs(q[..., 2]) - .10))(p - K - V(-.42, 0, 0)); ring_b = lambda p: (lambda q: np.maximum(np.abs(np.hypot(q[..., 0], q[..., 2]) - RR) - .060, np.abs(q[..., 1]) - .10))(p - K - V(.42, 0, 0))
HC, HR = V(0, 4.35, -1.55), 3.15; hl = fa("halo"); LP = [HC + V(np.sin(a) * HR, np.cos(a) * HR, 0) for a in np.arange(10) * np.pi / 5]        # the ten lights of the Tree, each joined to every other
for i in range(10):
    with hl.at(*LP[i]): hl.turned("lamp", [(0, -.18), (.12, -.12), (.17, 0), (.12, .12), (0, .18)], 10)
    for j in range(i): hl.tube("web", [LP[i], LP[j]], .015, 4)
hl.tube("gold", [HC + V(np.sin(a) * HR, np.cos(a) * HR, 0) for a in np.linspace(0, 2 * np.pi, 61)], .028, 5)
for s, key in ((1, "ray_l"), (-1, "ray_r")):
    for y in np.linspace(.3, 2.4, 9): c = shell(.22, y) if s > 0 else V(-.30, y - .1, .92); fa(key).tube("ray", [K + (c - K) * k for k in np.linspace(.05, 1, 6)], .018, 4)
# an eye that opens on the back of each hand
EH = hand((0, 1.285, .45)); EHB = hand((.0, 1.04, .52))
def eye_flat(m, c, d, w):
    with along(m, c, V(*c) + V(0, 1, 0), d):
        q = [(w * np.sin(a) if False else x, 0, z) for x, z in ()]; n = 14; rim = [(w * np.cos(a), .02, w * .52 * np.sin(a) * abs(np.sin(a)) ** .3) for a in np.arange(n) * 2 * np.pi / n]; m.face("eye", *rim, out=(0, 1, 0)); m.face("eye_p", *[(.11 * w * np.cos(a), .035, w * .47 * np.sin(a)) for a in np.arange(8) * np.pi / 4], out=(0, 1, 0))
FD = hand((1, 0, 0)) - hand((0, 0, 0)); eye_flat(fa("eye_l"), EH + V(0, .02, 0), hand((0, 0, 1)) - hand((0, 0, 0)), .44 * HK); eye_flat(fa("eye_r"), M_(EHB) + V(0, .06, 0), M_(hand((0, 0, 1)) - hand((0, 0, 0))), .40 * HK)

BONES = [("root", None, (0, 0, 0)), ("body", 0, (0, 0, -.6)), ("steel", 1, (0, 1.4, -.9)), ("bone", 1, (0, 1.4, -.9)), ("neck", 1, at(to((0, 2.35, 1.35)))), ("head", 4, at(to((0, 2.68, 2.20)))), ("jaw", 5, at(to((0, 2.50, 2.56)))), ("ear_l", 5, at(to(EAR))), ("ear_r", 5, at(to(mirror(EAR)))), ("lid_l", 5, at(to(EC))), ("lid_r", 5, at(to(mirror(EC)))), ("third", 5, at(to(T3))), ("core", 1, at(K)), ("ring_a", 1, at(K)), ("ring_b", 1, at(K)), ("halo", 1, at(HC)), ("lock", 4, at(to(low)))]
for s, up in (("l", 2), ("r", 3)):
    g = (lambda c: at(c)) if s == "l" else (lambda c: at(mirror(c))); n = len(BONES); BONES += [(f"arm_{s}", up, g(SH)), (f"fore_{s}", n, g(EL)), (f"hand_{s}", n + 1, g(WR)), (f"eye_{s}", n + 2, g(EH if s == "l" else EHB))]
    for i, J in enumerate(FG):
        for j in range(3): BONES.append((f"f{i}{'abc'[j]}_{s}", n + 2 if j == 0 else len(BONES) - 1, g(hand(J[j]))))
flow = lambda a, b, p, q: (lambda v: (lambda k: {a: 1 - k, b: k})(np.clip((v - V(*p)) @ (V(*q) - V(*p)) / ((V(*q) - V(*p)) @ (V(*q) - V(*p))), 0, 1)))
SKIN = {"span": lambda v: {"steel": across(v[:, 0]), "bone": 1 - across(v[:, 0])}, "collar": lambda v: {"neck": np.ones(len(v))}, "stay_l": flow("steel", "arm_l", (TX, 5, BZ), EL), "stay_r": flow("bone", "arm_r", TR, M_(EL)), "half_arm": flow("bone", "arm_r", M_(SH) + V(.35, -.2, 0), M_(SH + (EL - SH) * .30)), "arm_fore": flow("arm_r", "fore_r", M_(SH + (EL - SH) * .76), M_(EL + (WR - EL) * .26)), "fore_hand": flow("fore_r", "hand_r", M_(EL + (WR - EL) * .80), M_(hand((0, .88, .28)))),
    "ray_l": flow("core", "steel", K, shell(.22, 1.4)), "ray_r": flow("core", "bone", K, (-.30, 1.4, .92))}
for i, J in enumerate(FG):
    for j in (0, 1): b = V(*J[j]); a = V(FG[i][0][0] * .8, .88, .7) if j == 0 and i < 4 else V(*J[max(j - 1, 0)]); SKIN[f"f{i}{'ab'[j]}_link"] = flow("hand_r" if j == 0 else f"f{i}a_r", f"f{i}{'ab'[j]}_r", M_(hand(b + (a - b) * .35)), M_(hand(b + (V(*J[j + 1]) - b) * .35)))
def pelt_skin(v): h = ss(1.75, 2.15, v[:, 2]) * 0; n = ss(1.0, 1.35, v[:, 2]); return {"neck": n, "body": 1 - n}

def build():
    H_ = ((-.80, 2.15, 1.95), (.80, 3.45, 3.32)); EA = ((-1.0, 2.85, 2.05), (1.0, 4.05, 2.75)); EB = ((-.52, 2.60, 2.60), (.52, 3.10, 3.08)); CO = lambda r: (at(K - r), at(K + r)); flip = lambda f: lambda p: f(p * V(-1, 1, 1))
    def box(pts, r): a = np.array([at(mirror(V(*c))) for c in pts]); return at(a.min(0) - r), at(a.max(0) + r)
    P = {"hide": (head, *H_, .019, "head"), "hide_n": (pelt, (-.95, 1.3, .7), (.95, 3.35, 2.8), .028, pelt_skin), "hide_f": (ears, *EA, .015, "ear_"),
        "muzzle": (muzzle, *H_, .014, "head"), "jaw": (jaw_, (-.35, 2.2, 2.4), (.35, 2.6, 3.25), .014, "jaw"), "maw": (maw, (-.3, 2.35, 2.4), (.3, 2.6, 3.15), .016, "head"), "nose": (nose, (-.15, 2.55, 3.05), (.15, 2.80, 3.30), .008, "head"), "fang": (fangs, (-.2, 2.2, 3.0), (.2, 2.6, 3.25), .008, "head"), "tooth": (teeth, (-.25, 2.35, 2.75), (.25, 2.6, 3.15), .008, "jaw"),
        "inner": (ear_in, *EA, .011, "ear_"), "tuft": (tufts, *EA, .012, "ear_"), "brow": (brow, *H_, .010, "head"),
        "orb": (orb, *EB, .011, "head"), "iris": (on_eye(lambda s, u: np.hypot(s, u) - .165, .006), *EB, .008, "head"), "iris_b": (on_eye(lambda s, u: np.hypot(s, u * .9) - .085, .010), *EB, .008, "head"), "pupil": (on_eye(lambda s, u: np.hypot(s / .20, u) - .125, .015), *EB, .006, "head"), "glint": (on_eye(lambda s, u: np.hypot(s + .055, u - .050) - .026, .020), *EB, .006, "head"), "lid": (lid, *EB, .009, "lid_"), "lid_b": (lid_b, *EB, .009, "head"),
        "third": (eye3(1., .014), (-.2, 2.85, 2.6), (.2, 3.35, 3.2), .008, "third"), "third_p": (eye3(.2, .020), (-.2, 2.85, 2.6), (.2, 3.35, 3.2), .007, "third")}
    P |= {"worn": (worn, *H_, .012, "head"), "worn_rim": (worn_rim, *H_, .012, "head"), "grin": (grin, (-.8, 2.35, 2.45), (-.1, 2.8, 3.1), .009, "head"), "slime:jaw": (drips(D_JAW), (-.25, 1.8, 2.8), (.22, 2.45, 3.15), .012, "jaw")}
    for k in ("hide", "hide_n", "hide_f", "muzzle", "jaw", "nose", "brow", "inner", "tuft", "iris", "lid_b"):       # each half of the head has its own
        f, lo, hi, h, b = P[k]; mid = k in ("hide", "hide_n", "muzzle", "jaw", "nose"); P[k] = ((kept if mid else own)(f), lo, hi, h, b); P["dead_" + k.replace("_", ":" if k != "lid_b" else "_")] = ((dead if mid else other)(f), lo, hi, h, b)
    for k in ("iris_b", "lid", "glint"): P[k] = (own(P[k][0]), *P[k][1:])                                          # the dead eye has no lid and no light of its own
    del P["dead_brow"]
    P |= {"rift:head": (rift(head), (-.2, 2.15, 1.95), (.2, 3.45, 3.32), .011, "head"), "rift:neck": (rift(pelt), (-.2, 1.3, .7), (.2, 3.35, 2.8), .016, pelt_skin), "bare": (bare, *H_, .012, "head"), "flesh": (flesh, *H_, .011, "head")}
    set_ = set(P)                                   # these belong to the head and are set on the shoulders afterwards
    P |= {"heart": (heart, (-.9, .3, -.8), (.9, 2.4, .6), .045, "body"), "core": (core, *CO(.45), .024, "core"), "slit": (slit, *CO(.45), .009, "core"), "ring_a": (ring_a, *CO(1.4), .020, "ring_a"), "ring_b": (ring_b, *CO(1.4), .020, "ring_b"),
        "bone:vert": (vert, (-.50, -4.8, -1.80), (.50, 2.95, -.70), .030, "body")}
    TB = ((-1.75, -.35, -1.45), (.02, 3.05, 1.25))
    for k, f, b in (("ribs", ribs, TB), ("breast", breast, TB), ("clav", clav, TB), ("blade", blade, ((-1.9, 1.1, -1.4), (-.3, 2.95, -.4)))): P["bone:" + k] = (flip(f), *b, .026, "bone")
    P["bone:horns"] = (flip(horns), *box([c for q in HORN for c in q], .26), .030, "bone"); P["bone:upper"] = (flip(upper), *box((SH, EL), .55), .030, "arm_r"); P["bone:lower"] = (flip(lower_), *box((EL, WR), .55), .030, "fore_r"); P["bone:palm"] = (flip(palm), *box([hand(c) for c in ((-.9, .55, -.3), (.9, 1.15, 1.1), (-.9, .6, 1.1), (.9, .6, -.3))], .10), .028, "hand_r")
    P["crack:upper"] = (cracks(flip(upper), 1), *P["bone:upper"][1:3], .020, "arm_r"); P["crack:lower"] = (cracks(flip(lower_), 2), *P["bone:lower"][1:3], .020, "fore_r"); P["crack:horns"] = (cracks(flip(horns), 3), *P["bone:horns"][1:3], .020, "bone"); P["crack:ribs"] = (cracks(flip(ribs), 5), *TB, .020, "bone")
    CB_ = ((-1.75, -.10, -1.35), (-.05, 2.95, 1.25)); AB, FB_ = box((SH, EL), .50), box((EL, WR), .75); HB_ = box([hand(c) for c in ((-1.0, .55, -.3), (1.0, 1.25, 1.2), (-1.0, .6, 1.2), (1.0, .6, -.3))], .10)
    P |= {"skin:arm": (flip(arm_skin), *AB, .032, "arm_r"), "skin:fore": (flip(fore_skin), *FB_, .032, "fore_r"), "skin:hand": (flip(hand_skin), *HB_, .032, "hand_r"), "skin:chest": (flip(chest_skin), *CB_, .036, "bone"),
        "sinew:arm": (flip(cords(SH, EL, 5, .24, 1)), *AB, .030, "arm_r"), "sinew:fore": (flip(cords(EL, WR, 5, .24, 2)), *FB_, .030, "fore_r"),
        "slime:chest": (drips(D_CHEST), (-1.35, -1.4, -.1), (-.15, .95, 1.0), .028, "bone"), "slime:el": (flip(drips(D_EL)), *box([V(*d[:3]) for d in D_EL] + [V(*d[:3]) - V(0, d[3], 0) for d in D_EL], .12), .026, "fore_r"), "slime:hand": (flip(drips(D_HAND)), *box([V(*d[:3]) for d in D_HAND] + [V(*d[:3]) - V(0, d[3], 0) for d in D_HAND], .12), .026, "hand_r")}
    for i, j, seed in ((0, 0, 1.1), (1, 1, 2.6), (2, 0, 3.9), (3, 1, .4), (4, 0, 5.3)): P[f"skin:f{i}{j}"] = (flip(finger_skin(i, j, seed)), *box([hand(FG[i][j]), hand(FG[i][j + 1])], .36), .028, f"f{i}{'abc'[j]}_r")
    for i, J in enumerate(FG):
        for j in range(3): P[("bone:" if j < 2 else "claw:") + f"f{i}{j}"] = (flip(digit(i, j)), *box([hand(J[j]), hand(J[j + 1])], .36), .024, f"f{i}{'abc'[j]}_r")
    return P, set_

ITEMS = []; NAMES = [b[0] for b in BONES]; BIND = {}
def one(i):                                         # shapes are functions, so each worker inherits them and gets a number
    import time; k, (f, lo, hi, h, _) = ITEMS[i]; t = time.time(); m = mesh(f, lo, hi, h); return k, thin(f, m, .45 if k.startswith("hide") else .30), time.time() - t
def rows(b, v):                                     # how much each point follows each bone
    W = np.zeros((len(v), len(BONES)), np.float32)
    if isinstance(b, float): b = (lambda k: lambda v: {"steel": np.full(len(v), k), "bone": np.full(len(v), 1 - k)})(b)
    b = b if callable(b) else SKIN.get(b, b)
    if callable(b): b = b(v)
    elif b.endswith("_"): l = 1. * (v[:, 0] > 0); b = {b + "l": l, b + "r": 1 - l}
    else: b = {b: 1.}
    for name, w in b.items(): W[:, NAMES.index(name)] += w
    return W
def weights(part, v): W = BIND[part]; o = np.argsort(-W, 1)[:, :4]; w = np.take_along_axis(W, o, 1); return o.astype(np.uint8), (w / np.maximum(w.sum(1, keepdims=True), 1e-6)).astype(np.float32)
if __name__ == "__main__":
    import multiprocessing as mp
    P, on_head = build(); ITEMS[:] = P.items(); order = sorted(range(len(ITEMS)), key=lambda i: -np.prod((V(*ITEMS[i][1][2]) - V(*ITEMS[i][1][1])) / ITEMS[i][1][3]))
    with mp.get_context("fork").Pool(4) as pool: got = list(pool.imap_unordered(one, order, 1))
    print("empty", [k for k, m, _ in got if not len(m[2])])
    print("slowest", sorted(((round(s, 1), k) for k, _, s in got), reverse=True)[:6]); got = {k: m for k, m, _ in got}; heap = {}
    for k in P: v, n, t = got[k]; W = rows(P[k][4], v); heap.setdefault(k.split(":")[0], []).append((to(v) if k in on_head else v, n, t, W))
    for b, m in F.items():
        for k, (v, n, t) in m.done("b").items(): W = rows(b, v); heap.setdefault(k, []).append((to(v) if b in ("head", "collar", "lock") else v, n, t, W))
    made = {}
    for k, L_ in heap.items(): o = np.cumsum([0] + [len(x[0]) for x in L_]); made[k] = (np.concatenate([x[0] for x in L_]).astype(np.float32), np.concatenate([x[1] for x in L_]), np.concatenate([x[2] + i for x, i in zip(L_, o)])); BIND[k] = np.concatenate([x[3] for x in L_])
    for k, m in sorted(made.items(), key=lambda x: -len(x[1][2]))[:8]: print(k, len(m[2]))
    write_glb(OUT / "vao.glb", "Vao", made, BONES, weights)

"""Sculpts Vao, the second of the ten aspects (Yesod, the Foundation: what joins and carries across): a cat as tall as a tower block, torn in two at the waist.
Only the bridge that is its spine still holds the halves together, with threads of light in the wound. When it opens, the halves walk apart and the light between them shows.
Written in units of eleven metres; the scene scales it up. Writes godot/showcase/vao.glb, a skeleton with everything on it.
Usage: python tools/sculpt/vao.py      (needs numpy, scipy, pillow and fast-simplification)
"""
from facets import Facets
from mapinguard import fur, least, most, turn_, unit
from ruined import rough
from seaside import *

at = lambda c: tuple(map(float, c))
rng = np.random.default_rng(9)
mirror = lambda c: V(-c[0], c[1], c[2])

# ---- the cat --------------------------------------------------------------
FRONT, BACK = .42, -.66                             # where the wound begins, seen from its head and from its tail
trunk = lambda p: smin(smin(ell(p, (0, 1.98, 1.12), (.70, .80, .84)), ell(p, (0, 1.98, -1.52), (.70, .76, .92)), .30), cap(p, (0, 2.06, .90), (0, 2.08, -1.20), .62, .60), .25)
neck = lambda p: cap(p, (0, 2.30, 1.40), (0, 2.70, 2.25), .62, .47)
bulk = lambda p: smin(trunk(p), neck(p), .22)
ruff = lambda p: fur(turn_(p, 0, 1.3, .8), p[..., 1] - .5 * p[..., 2], .30, .42, .10) * ss(1.10, 1.75, p[..., 2])
shag = lambda p: fur(turn_(p, 0, 0, 1.) + p[..., 2] * .9, p[..., 1], .40, .56, .050) * ss(1.75, 1.35, p[..., 1])
def tear(p): return .085 * np.abs(every_(p[..., 1] * 1.0 + .35 * np.abs(p[..., 0]), .34)) * 5 + .05 * np.sin(np.arctan2(p[..., 0], p[..., 1] - 2.0) * 7)
every_ = lambda u, gap: ((u / gap + .5) % 1 - .5) * gap
def half(s):                                        # s: 1 the front half, -1 the hind half; hollow for a while behind the wound
    edge = (lambda p: p[..., 2] - FRONT - tear(p)) if s > 0 else (lambda p: BACK - tear(p) - p[..., 2])
    def f(p):
        d = bulk(p) - (ruff(p) if s > 0 else 0) - shag(p); e = edge(p); return smax(smax(d, -e, .02), -np.maximum(bulk(p) + .085, e - .42), .03)
    return f
def lining(s):                                      # the light at the bottom of the wound
    z = FRONT + .40 if s > 0 else BACK - .40; return lambda p: np.maximum(bulk(p) + .07, np.abs(p[..., 2] - z) - .05) + .03 * np.sin(np.hypot(p[..., 0], p[..., 1] - 2.03) * 34)
def hoops(p): return least(*[np.maximum(np.abs(trunk(p) + o) - .026, np.abs(p[..., 2] - z) - .034) for z, o in ((FRONT + .14, .11), (FRONT - .02, .19), (FRONT - .15, .30), (BACK - .14, .11), (BACK + .02, .19), (BACK + .15, .30))])       # ribs, made like girders
lines = lambda p: np.abs(every_(p[..., 1] + .10 * np.sin(p[..., 2] * 2.7 + 1) + .035 * np.sin(p[..., 2] * 8.3), .215)) - .017 * ss(2.62, 2.2, p[..., 1])
def marks(s): return paint(half(s), lambda p: most(lines(p), 1.45 + .12 * np.sin(p[..., 2] * 5) - p[..., 1], p[..., 1] - 2.62, p[..., 2] - 1.55 + .2 * np.sin(p[..., 1] * 9), .30 - np.abs(p[..., 0]), (FRONT + .16 - p[..., 2]) if s > 0 else (p[..., 2] - BACK + .16)), .016)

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
ears = lambda p: ear_(p)
def ear_in(p): q = tilt(sx(p), EAR, .10, .34); return np.maximum(np.maximum(np.abs(q[..., 2] + .9 * q[..., 0] ** 2 - .030) - .012, np.abs(q[..., 0]) - .265 * (1 - q[..., 1] / .84) + .045), -.02 - q[..., 1])
def tufts(p): q = tilt(sx(p), EAR, .10, .34); return least(*[rope(q, [(x, .02, .06), (x * .7 - .02, .22, .13), (x * .5 - .05, .40 + .3 * x, .12)], [.045, .032, .004], .01, 3) for x in (-.13, -.04, .06)])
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
WH = [[(.18, 2.60, 3.06), (.55, 2.68 + .10 * k, 3.16 - .06 * k), (.95, 2.66 + .24 * k, 3.02 - .10 * k), (1.28, 2.52 + .36 * k, 2.80 - .12 * k)] for k in (-1, 0, 1)]

# ---- legs -------------------------------------------------------------------
FL = [(.40, 1.86, 1.28), (.47, 1.02, 1.20), (.46, .24, 1.36)]; HL = [(.40, 1.85, -1.62), (.53, 1.18, -1.36), (.50, .74, -2.02), (.48, .20, -1.86)]
def paw(c):
    def f(p): q = sx(p); d = smin(ell(q, (c[0], .19, c[2] + .10), (.27, .19, .34)), ell(q, (c[0], .13, c[2] + .28), (.29, .135, .21)), .08); return smin(d, least(*[ell(q, (c[0] + x, .125, c[2] + z), (.095, .125, .15)) for x, z in ((-.19, .34), (-.065, .42), (.065, .42), (.19, .34))]), .035)
    return f
PF, PH = paw(FL[2]), paw(HL[3])
fore = lambda p: smax(smin(rope(sx(p), FL, [.36, .23, .185], .10, 5), PF(p), .10) - fur(turn_(sx(p), .46, 1.25, .5), p[..., 1], .34, .50, .05) * ss(.7, 1.1, p[..., 1]), .012 - p[..., 1], .03)
hind = lambda p: smax(smin(smin(rope(sx(p), HL[:2], [.54, .30], .10, 5), rope(sx(p), HL[1:], [.30, .175, .165], .06, 5), .10), PH(p), .10) - fur(turn_(sx(p), .5, -1.6, .6), p[..., 1], .36, .52, .06) * ss(.9, 1.3, p[..., 1]), .012 - p[..., 1], .03)
sock = lambda f: paint(f, lambda p: p[..., 1] - .46 - .06 * np.sin(np.arctan2(p[..., 0], p[..., 2]) * 22 + p[..., 0] * 30), .016)
band = lambda f: paint(f, lambda p: most(np.abs(every_(p[..., 1] + .05 * np.sin(p[..., 2] * 9), .20)) - .014, .62 - p[..., 1], p[..., 1] - 1.5, .30 - np.abs(p[..., 0])), .016)
claw = lambda c: lambda p: least(*[rope(sx(p), [(c[0] + x, .15, c[2] + z), (c[0] + x * 1.05, .14, c[2] + z + .13), (c[0] + x * 1.08, .03, c[2] + z + .19)], [.040, .032, .005], .01, 3) for x, z in ((-.19, .42), (-.065, .50), (.065, .50), (.19, .42))])

# ---- the tail: fur first, then nothing but cable ------------------------------
TL = [(0, 2.18, -2.30), (0, 2.12, -2.82), (0, 2.42, -3.30), (0, 3.10, -3.52), (0, 3.80, -3.40), (0, 4.36, -3.42), (0, 4.72, -3.72)]; TC = np.array(smooth(TL, 8))
tail = lambda p: smax(rope(p, TL[:4], [.23, .20, .18, .17], .03, 6) - fur(p[..., 2] * 1.2 + np.arctan2(p[..., 0], .2) * .2, -p[..., 1] - p[..., 2], .2, .3, .04), p[..., 1] - 2.86 - .10 * np.abs(every_(np.arctan2(p[..., 0], p[..., 2] + 3.45), .8)) * 3, .02)
TB = [f"tail_{i}" for i in range(1, 7)]
def tail_skin(v):
    k = np.argmin(np.linalg.norm(v[:, None] - TC[None], axis=2), 1) / 8.; W = {}
    for i, n in enumerate(TB): W[n] = np.clip(1 - np.abs(np.clip(k, .5, 5.5) - .5 - i), 0, 1)
    return W

# ---- the bridge on its back ---------------------------------------------------
across = lambda z: np.clip((z - BACK) / (FRONT - BACK), 0, 1)      # 1 goes with the front half, 0 with the hind half
F = {}                                              # flat-faced parts, by what they hang on: a bone, or a number for `across`
def fa(b): return F.setdefault(b, Facets())
side_ = lambda z: "chest" if z > 0 else "hips"
ZT = (1.12, -1.52); DY = 2.93; TOP = (5.05, 4.90); W2 = .40
for z, top in zip(ZT, TOP):
    m = fa(side_(z))
    for s in (-1, 1):
        x = s * W2
        with m.at(x, 0, z): m.box("steel", -.085, .085, 2.35, top, -.115, .115); m.box("steel_b", -.115, .115, 2.35, DY + .16, -.15, .15); [m.box("steel_b", -.10, .10, y, y + .035, -.13, .13) for y in np.arange(DY + .45, top - .1, .38)]; m.box("gold", -.105, .105, top, top + .05, -.135, .135)
        with m.at(x, top + .05, z): m.turned("gold", [(.10, 0), (.105, .05), (.05, .10), (.085, .17), (.075, .25), (.02, .34), (.0, .52)], 10)
        m.box("glow", x - .025, x + .025, top - .28, top - .10, z - .121, z + .121)
    for y in (DY + .62, DY + 1.30, top - .20):
        m.box("steel", -W2, W2, y, y + .12, z - .07, z + .07)
    for y0, y1 in ((DY + .74, DY + 1.30), (DY + 1.42, top - .20)):
        for a, b in ((-1, 1), (1, -1)): m.tube("steel_b", [(a * (W2 - .08), y0, z), (b * (W2 - .08), y1, z)], .028, 4)
def slab(m, z0, z1, broken=False):
    m.box("steel", -.36, .36, DY - .085, DY, z0, z1); m.box("road", -.27, .27, DY, DY + .018, z0, z1); n = max(1, round((z1 - z0) / .16))
    for i in range(n): a = z0 + (z1 - z0) * (i + .25) / n; m.box("line", -.010, .010, DY + .018, DY + .024, a, a + (z1 - z0) / n * .5)
    for s in (-1, 1):
        for h in (.05, .115): m.box("steel_b", s * .345 - .008, s * .345 + .008, DY + h, DY + h + .014, z0, z1)
        for i in range(n * 2): a = z0 + (z1 - z0) * (i + .5) / n / 2; m.box("steel_b", s * .345 - .007, s * .345 + .007, DY, DY + .12, a - .007, a + .007)
        m.tube("steel_b", [(s * .34, DY - .10, z0), (s * .20, DY - .19, (z0 + z1) / 2), (s * .34, DY - .10, z1)], .018, 4)
slab(fa("chest"), FRONT + .04, 1.80); slab(fa("hips"), -2.12, BACK - .04)
NS = 6
for i in range(NS):
    a, b = BACK + (FRONT - BACK) * i / NS, BACK + (FRONT - BACK) * (i + 1) / NS; slab(fa(round((i + .5) / NS, 3)), a + .012, b - .012)
with fa("chest").at(0, DY - .06, 1.80, lean=.42): slab_ = fa("chest"); slab_.box("steel", -.36, .36, -.06, .02, 0, .26); slab_.box("road", -.27, .27, .02, .035, 0, .22)       # broken ends that hang over its neck and its tail
with fa("hips").at(0, DY - .06, -2.36, lean=-.42): slab_ = fa("hips"); slab_.box("steel", -.36, .36, -.06, .02, 0, .26); slab_.box("road", -.27, .27, .02, .035, .03, .26)
def post(z, s):
    m = fa(side_(z)); m.tube("iron", [(s * .32, DY, z), (s * .32, DY + .42, z), (s * .27, DY + .50, z), (s * .20, DY + .50, z)], .011, 5); m.box("glow", s * .20 - .035, s * .20 + .035, DY + .465, DY + .495, z - .022, z + .022)
for z in (.62, .92, 1.42, 1.68, -.86, -1.18, -1.86, -2.06):
    for s in (-1, 1): post(z, s)
def car(z, x, part, turn_a=0.):
    m = fa(side_(z))
    with m.at(x, DY + .018, z, turn=turn_a, size=.090):
        m.box(part, -.85, .85, .35, 1.0, -2., 2.); m.slab("dark", [(-.75, 1.0), (.75, 1.0)], [(-.62, 1.55), (.62, 1.55)], -1.2, .9); m.box(part, -.62, .62, 1.55, 1.62, -1.15, .85)
        for a in (-1, 1):
            for b in (-1.25, 1.25): m.box("dark", a * .85 - .12, a * .85 + .12, 0, .62, b - .32, b + .32)
        m.box("glow", -.7, -.4, .6, .8, 2., 2.03); m.box("glow", .4, .7, .6, .8, 2., 2.03)
for q in ((.72, -.13, "car_a", .15), (1.40, .13, "car_b", 3.1), (-.92, .13, "car_c", 3.4), (-1.80, -.13, "car_a", -.1), (-1.30, -.14, "car_b", .3)): car(*q)
sag = lambda t: 4 * t * (1 - t)
def cable_y(z): t = (z - ZT[1]) / (ZT[0] - ZT[1]); return TOP[1] + (TOP[0] - TOP[1]) * t - 1.42 * sag(t)
wire = fa("span")
for s in (-1, 1):
    wire.tube("cable", [(s * W2, cable_y(z), z) for z in np.linspace(ZT[1], ZT[0], 31)], .034, 6)
    for z in np.linspace(ZT[1] + .16, ZT[0] - .16, 17): wire.tube("cable", [(s * .36, DY + .02, z), (s * W2, cable_y(z), z)], .009, 4)
    for t, end in (((s * W2, TOP[0], ZT[0]), (s * .34, 2.96, 2.02)), ((s * W2, TOP[1], ZT[1]), (s * .22, 2.38, -2.52))):
        a, b = V(*t), V(*end); m = fa(side_(t[2])); q = [a + (b - a) * k - V(0, .22 * sag(k), 0) for k in np.linspace(0, 1, 13)]; m.tube("cable", q, .034, 6)
        for k in (2, 4, 6, 8): c = q[k]; m.tube("cable", [c, (s * .36, DY, c[2])], .009, 4) if abs(c[2]) < 1.8 or c[2] < 0 and c[2] > -2.1 else None
        with m.at(*b): m.box("steel_b", -.09, .09, -.14, .06, -.10, .10)
# cable for whiskers and for the end of the tail, and frayed ends that spark
hd, tl = fa("head"), fa("tail")
for q in WH:
    for s in (-1, 1): c = smooth([(s * x, y, z) for x, y, z in q], 4); hd.tube("cable", c, np.linspace(.020, .007, len(c)), 5); hd.tube("spark", c[-3:], [.010, .020, .004], 5)
N = len(TC); k0 = 20
for j in range(7):
    a0 = j * 2 * np.pi / 7; pts = []; r = []
    for i in range(k0, N):
        t = (i - k0) / (N - 1 - k0); T = unit(*(TC[min(i + 1, N - 1)] - TC[i - 1])); u = V(1, 0, 0); w = np.cross(T, u); a = a0 + t * 5.; R = .115 + .42 * max(0, t - .72) ** 1.3 * (2.2 + .9 * np.sin(j * 2.1)); pts.append(TC[i] + R * (np.cos(a) * u + np.sin(a) * w)); r.append(.052 - .030 * max(0, t - .7) / .3)
    tl.tube("cable", pts, r, 6); tl.tube("spark", [pts[-2], pts[-1], pts[-1] + unit(*(pts[-1] - pts[-2])) * .10], [.026, .038, .003], 5)
with tl.at(*TC[k0 + 1], lean=-.1): tl.turned("gold", [(.17, -.06), (.19, -.03), (.19, .05), (.16, .08)], 12)
# a collar of cable, with a padlock where a cat has its bell, and the small ones that people left
CA, CB = V(0, 2.42, 1.70), unit(0, .43, .90); C1 = np.cross(V(1, 0, 0), CB)
def round_neck(a, out):
    d = V(1, 0, 0) * np.sin(a) + C1 * np.cos(a); lo, hi = .2, 1.6
    for _ in range(18): m = (lo + hi) / 2; lo, hi = (m, hi) if (bulk((CA + d * m)[None]) - ruff((CA + d * m)[None]))[0] < out else (lo, m)
    return CA + d * lo
ch = fa("chest"); neck_ring = [round_neck(a, .03) for a in np.linspace(0, 2 * np.pi, 41)[:-1]]
nr = np.array(neck_ring); nr = (np.roll(nr, 2, 0) + np.roll(nr, 1, 0) + nr + np.roll(nr, -1, 0) + np.roll(nr, -2, 0)) / 5; nr = nr + np.array([unit(*(x - CA)) for x in nr]) * .05
for o in (-.05, .05): ch.tube("cable", list(nr + CB * o) + [nr[0] + CB * o, nr[1] + CB * o], .050, 6)
low = nr[np.argmin(nr[:, 1])]
def lock(m, c, k, part, turn_a=0., lean=0.):
    with m.at(*c, turn=turn_a, lean=lean, size=k):
        m.box(part, -.5, .5, -1.25, -.35, -.20, .20); m.box("gold", -.56, .56, -1.31, -1.20, -.24, .24); m.box("gold", -.56, .56, -.43, -.32, -.24, .24); m.tube("iron", [(-.32, -.35, 0), (-.32, .05, 0), (-.22, .27, 0), (0, .36, 0), (.22, .27, 0), (.32, .05, 0), (.32, -.35, 0)], .085, 6)
        m.box("dark", -.07, .07, -1.02, -.80, .20, .22); m.box("dark", -.13, .13, -.83, -.63, .20, .22)
lock(ch, low + V(0, -.02, .07), .40, "gold_b", 0, -.12)
for i, a in enumerate(np.linspace(0, 2 * np.pi, 27)[:-1]):
    c = nr[int(a / (2 * np.pi) * 40) % 40]; d = c - CA
    if np.linalg.norm(c - low) < .24 or c[1] > 2.8: continue
    lock(ch, c + unit(*d) * .05 + V(0, -.03, 0), .105 + .03 * (i % 3), "lock_" + "abcd"[i % 4], np.arctan2(d[0], max(d[2], .05)), 0)

# ---- threads of light -----------------------------------------------------------
def rim(z, a, off=.16):
    d = V(np.sin(a), np.cos(a), 0); c = V(0, 2.03, z); lo, hi = 0., 1.5
    for _ in range(16): m = (lo + hi) / 2; lo, hi = (m, hi) if trunk((c + d * m)[None])[0] < -off else (lo, m)
    return c + d * lo
for i in range(22):
    a = i * 2 * np.pi / 22 + rng.normal(0, .08); b = a + rng.normal(0, .35); A_, B_ = rim(FRONT + .30, a, rng.uniform(.12, .32)), rim(BACK - .30, b, rng.uniform(.12, .32)); c = (A_ + B_) / 2 * V(1, 1, 1); c = c + (V(0, 2.03, c[2]) - c) * rng.uniform(.25, .75)
    wire.tube("thread", smooth([B_, c, A_], 7), rng.choice([.010, .016, .024]), 4)
K = V(0, 4.25, -.18)                                # what they lead to: a core in two rings that hold each other
core = lambda p: L(p - K) - .30
slit = lambda p: smax(np.abs(L(p - K) - .305) - .012, np.minimum(np.hypot((p[..., 0] - K[0]) / .055, (p[..., 1] - K[1]) / .22) * .055 - .055 + 9 * (np.abs(p[..., 2] - K[2]) < .1), 9), .004)
RR = .66; ring_a = lambda p: (lambda q: np.maximum(np.abs(np.hypot(q[..., 0], q[..., 1]) - RR) - .050, np.abs(q[..., 2]) - .085))(p - K - V(-.33, 0, 0)); ring_b = lambda p: (lambda q: np.maximum(np.abs(np.hypot(q[..., 0], q[..., 2]) - RR) - .050, np.abs(q[..., 1]) - .085))(p - K - V(.33, 0, 0))
hl = fa("halo"); LP = [K + V(np.sin(a) * 1.75, np.cos(a) * 1.75, 0) for a in np.arange(10) * np.pi / 5]        # the ten lights of the Tree, each joined to every other
for i in range(10):
    with hl.at(*LP[i]): hl.turned("lamp", [(0, -.12), (.085, -.085), (.12, 0), (.085, .085), (0, .12)], 10)
    for j in range(i): hl.tube("web", [LP[i], LP[j]], .013, 4)
hl.tube("gold", [K + V(np.sin(a) * 1.75, np.cos(a) * 1.75, 0) for a in np.linspace(0, 2 * np.pi, 61)], .016, 5)
ry = fa("ray"); RT = [(s * W2, t + .3, z) for s in (-1, 1) for t, z in zip(TOP, ZT)] + [at(rim(z, a, .10)) for z in (FRONT + .1, BACK - .1) for a in np.linspace(-1.5, 1.5, 7)] + [(s * .36, DY, z) for s in (-1, 1) for z in (.9, 1.6, -1.2, -2.0)]
for q in RT: c = V(*q); ry.tube("ray", [K + (c - K) * k - V(0, .10 * sag(k), 0) for k in np.linspace(.05, 1, 8)], .018, 4)
def ray_skin(v): k = np.clip(np.linalg.norm(v - K, axis=1) / 1.6, 0, 1); f = (v[:, 2] > K[2]) * 1.; return {"core": 1 - k, "chest": k * f, "hips": k * (1 - f)}
# eyes that open along its sides
PK = [(z, y, r) for z, y, r in ((1.42, 2.28, .15), (1.05, 1.82, .19), (.78, 2.36, .12), (-1.02, 2.30, .15), (-1.50, 1.98, .20), (-1.95, 2.28, .13))]
def peek(k, out, only): return paint(half(only), lambda p: most(least(*[np.maximum(np.hypot(p[..., 2] - z, np.abs(p[..., 1] - y) + r * .75) - r * 1.25, 0 * p[..., 2] - 9) if k > .5 else np.hypot((p[..., 2] - z) / .26, p[..., 1] - y) - r * .44 for z, y, r in PK]), .25 - np.abs(p[..., 0])), out)

BONES = [("root", None, (0, 0, 0)), ("chest", 0, (0, 2.0, 1.1)), ("hips", 0, (0, 2.0, -1.5)), ("neck", 1, (0, 2.35, 1.45)), ("head", 3, (0, 2.68, 2.20)), ("jaw", 4, (0, 2.50, 2.56)), ("ear_l", 4, EAR), ("ear_r", 4, at(mirror(EAR))), ("lid_l", 4, at(EC)), ("lid_r", 4, at(mirror(EC))), ("third", 4, at(T3)), ("core", 0, at(K)), ("ring_a", 0, at(K)), ("ring_b", 0, at(K)), ("halo", 0, at(K))]
for i, n in enumerate(TB): BONES.append((n, 2 if i == 0 else len(BONES) - 1, at(TC[i * 8 + (0 if i == 0 else 0)])))
for k, J, up in (("fore", FL, 1), ("hind", HL, 2)):
    for s, m in (("l", 1), ("r", -1)):
        pa = up
        for part, c in zip(("", "_low", "_paw"), J): BONES.append((f"{k}{part}_{s}", pa, (c[0] * m, c[1], c[2]))); pa = len(BONES) - 1
def leg_skin(k, lo, hi, lo2, hi2):
    def f(v): l = 1. * (v[:, 0] > 0); a = ss(lo, hi, v[:, 1]); b = ss(lo2, hi2, v[:, 1]); return {f"{k}{n}_{s}": w * x for s, x in (("l", l), ("r", 1 - l)) for n, w in (("", a), ("_low", (1 - a) * b), ("_paw", (1 - a) * (1 - b)))}
    return f
FS, HS = leg_skin("fore", .85, 1.20, .22, .42), leg_skin("hind", 1.02, 1.34, .58, .88)
def body_skin(v): f = (v[:, 2] > (FRONT + BACK) / 2) * 1.; n = ss(1.45, 1.85, v[:, 2] + .5 * (v[:, 1] - 2.3)); return {"chest": f * (1 - n), "neck": f * n, "hips": 1 - f}
def head_skin(v): return "head"

def build():
    BF, BB = ((-.95, 1.0, .25), (.95, 3.25, 2.80)), ((-.90, 1.0, -2.55), (.90, 2.95, -.50)); H_ = ((-.80, 2.15, 1.95), (.80, 3.45, 3.32)); EA = ((-1.0, 2.85, 2.05), (1.0, 4.05, 2.75)); EB = ((-.52, 2.60, 2.60), (.52, 3.10, 3.08)); CO = lambda r: (at(K - r), at(K + r))
    FB, HB = ((-.92, -.02, .75), (.92, 2.30, 2.05)), ((-1.05, -.02, -2.45), (1.05, 2.45, -.95)); T = V(.35, .20, .30)
    return {"hide": (half(1), *BF, .028, body_skin), "hide_b": (half(-1), *BB, .028, body_skin), "well": (lining(1), *BF, .030, "chest"), "well_b": (lining(-1), *BB, .030, "hips"), "rib": (hoops, (-.80, 1.1, -1.0), (.80, 2.95, .75), .020, body_skin),
        "mark": (marks(1), *BF, .018, body_skin), "mark_b": (marks(-1), *BB, .018, body_skin), "mark_c": (band(fore), *FB, .018, FS), "mark_d": (band(hind), *HB, .018, HS),
        "hide_c": (head, *H_, .019, "head"), "hide_d": (fore, *FB, .025, FS), "hide_e": (hind, *HB, .025, HS), "hide_f": (ears, *EA, .015, "ear_"), "hide_g": (tail, (-.35, 1.75, -3.85), (.35, 3.05, -2.05), .020, tail_skin),
        "sock": (sock(fore), *FB, .018, FS), "sock_b": (sock(hind), *HB, .018, HS), "claw": (claw(FL[2]), (.10, .0, 1.6), (.85, .3, 2.2), .012, FS), "claw_r": (claw(FL[2]), (-.85, .0, 1.6), (-.10, .3, 2.2), .012, FS), "claw_b": (claw(HL[3]), (.10, .0, -1.6), (.85, .3, -1.0), .012, HS), "claw_br": (claw(HL[3]), (-.85, .0, -1.6), (-.10, .3, -1.0), .012, HS),
        "muzzle": (muzzle, *H_, .014, "head"), "jaw": (jaw_, (-.35, 2.2, 2.4), (.35, 2.6, 3.25), .014, "jaw"), "maw": (maw, (-.3, 2.35, 2.4), (.3, 2.6, 3.15), .016, "head"), "nose": (nose, (-.15, 2.55, 3.05), (.15, 2.80, 3.30), .008, "head"), "fang": (fangs, (-.2, 2.2, 3.0), (.2, 2.6, 3.25), .008, "head"), "tooth": (teeth, (-.25, 2.35, 2.75), (.25, 2.6, 3.15), .008, "jaw"),
        "inner": (ear_in, *EA, .011, "ear_"), "tuft": (tufts, *EA, .012, "ear_"), "brow": (brow, *H_, .010, "head"),
        "orb": (orb, *EB, .011, "head"), "iris": (on_eye(lambda s, u: np.hypot(s, u) - .165, .006), *EB, .008, "head"), "iris_b": (on_eye(lambda s, u: np.hypot(s, u * .9) - .085, .010), *EB, .008, "head"), "pupil": (on_eye(lambda s, u: np.hypot(s / .20, u) - .125, .015), *EB, .006, "head"), "glint": (on_eye(lambda s, u: np.hypot(s + .055, u - .050) - .026, .020), *EB, .006, "head"), "lid": (lid, *EB, .009, "lid_"), "lid_b": (lid_b, *EB, .009, "head"),
        "third": (eye3(1., .014), (-.2, 2.85, 2.6), (.2, 3.35, 3.2), .008, "third"), "third_p": (eye3(.2, .020), (-.2, 2.85, 2.6), (.2, 3.35, 3.2), .007, "third"),
        "peek": (peek(1, .024, 1), *BF, .017, body_skin), "peek_b": (peek(1, .024, -1), *BB, .017, body_skin), "peek_p": (peek(0, .034, 1), *BF, .013, body_skin), "peek_q": (peek(0, .034, -1), *BB, .013, body_skin),
        "core": (core, *CO(.34), .022, "core"), "slit": (slit, *CO(.34), .009, "core"), "ring_a": (ring_a, *CO(1.1), .018, "ring_a"), "ring_b": (ring_b, *CO(1.1), .018, "ring_b")}

ITEMS = []; NAMES = [b[0] for b in BONES]; BIND = {}
def one(i):                                         # shapes are functions, so each worker inherits them and gets a number
    import time; k, (f, lo, hi, h, _) = ITEMS[i]; t = time.time(); m = thin(f, mesh(f, lo, hi, h), .50 if k.startswith('hide') else .30); return k, m, time.time() - t
def rows(b, v):                                     # how much each point follows each bone
    W = np.zeros((len(v), len(BONES)), np.float32)
    if b == "span": b = lambda v: {"chest": across(v[:, 2]), "hips": 1 - across(v[:, 2])}
    if isinstance(b, float): b = (lambda k: lambda v: {"chest": np.full(len(v), k), "hips": np.full(len(v), 1 - k)})(b)
    if b == "tail": b = tail_skin
    if b == "ray": b = ray_skin
    if callable(b): b = b(v)
    elif b.endswith("_"): l = 1. * (v[:, 0] > 0); b = {b + "l": l, b + "r": 1 - l}
    else: b = {b: 1.}
    for bone, w in b.items(): W[:, NAMES.index(bone)] += w
    return W
def weights(part, v): W = BIND[part]; o = np.argsort(-W, 1)[:, :4]; w = np.take_along_axis(W, o, 1); return o.astype(np.uint8), (w / np.maximum(w.sum(1, keepdims=True), 1e-6)).astype(np.float32)
if __name__ == "__main__":
    import multiprocessing as mp
    P = build(); ITEMS[:] = P.items(); order = sorted(range(len(ITEMS)), key=lambda i: -np.prod((V(*ITEMS[i][1][2]) - V(*ITEMS[i][1][1])) / ITEMS[i][1][3]))
    with mp.get_context("fork").Pool(4) as pool: got = list(pool.imap_unordered(one, order, 1))
    print("slowest", sorted(((round(s, 1), k) for k, _, s in got), reverse=True)[:6]); got = {k: m for k, m, _ in got}
    made = {k: got[k] for k in P}
    for k, m in made.items(): BIND[k] = rows(P[k][4], m[0])
    flat = {}
    for b, m in F.items():
        for k, (v, n, t) in m.done("b").items(): flat.setdefault(k, []).append((v, n, t, rows(b, v)))
    for k, L_ in flat.items(): o = np.cumsum([0] + [len(x[0]) for x in L_]); made[k] = (np.concatenate([x[0] for x in L_]), np.concatenate([x[1] for x in L_]), np.concatenate([x[2] + i for x, i in zip(L_, o)])); BIND[k] = np.concatenate([x[3] for x in L_])
    for k, m in sorted(made.items(), key=lambda x: -len(x[1][2]))[:10]: print(k, len(m[2]))
    write_glb(OUT / "vao.glb", "Vao", made, BONES, weights)

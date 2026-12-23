"""Sculpts Ladeira, the first of the ten aspects (Malkuth, the Kingdom): a tapir as tall as a tower block that has walked for so long that a steep old quarter grew on its back.
One of its tusks is the quarter's lift tower. When its body opens, the hill splits and layers of earth turn round a core of light.
Written in units of eight metres; the scene scales it up. Writes godot/showcase/ladeira.glb, a skeleton with everything on it.
Usage: python tools/sculpt/ladeira.py      (needs numpy, scipy, pillow and fast-simplification)
"""
from mapinguard import balls, every, least, most, unit, xyz
from ruined import rough
from seaside import *

at = lambda c: tuple(map(float, c))
rng = np.random.default_rng(21)

# ---- the tapir ----------------------------------------------------------
folds = lambda p: .012 * np.sin(p[..., 2] * 17 + 3 * np.sin(p[..., 1] * 3)) * np.sin(p[..., 1] * 7 + 1)
torso = lambda p: smin(smin(ell(p, (0, 1.78, -.45), (.98, .82, 1.30)), ell(p, (0, 1.86, .55), (.86, .84, .80)), .30), cap(p, (0, 2.02, .95), (0, 1.98, 1.65), .70, .52), .25)
SN = [(0, 1.84, 2.20), (0, 1.76, 2.56), (0, 1.60, 2.84), (0, 1.38, 2.96), (0, 1.22, 2.91)]; SR = [.42, .315, .235, .175, .135]
def skull(p):
    d = smin(ell(p, (0, 1.98, 1.92), (.52, .52, .62)), rope(p, SN, SR, .06, 6), .16); d = smin(d, ell(sx(p), (.25, 1.70, 2.12), (.25, .24, .38)), .10); return smin(d, ell(sx(p), (.30, 2.19, 2.12), (.17, .12, .22)), .10)
jaw_ = lambda p: smin(ell(p, (0, 1.46, 2.16), (.31, .17, .50)), ell(p, (0, 1.41, 2.50), (.19, .12, .20)), .10)
rings_ = lambda p: .007 * np.sin(p[..., 1] * 40 + p[..., 2] * -26) * ss(2.65, 2.85, p[..., 2])
head = lambda p: smax(skull(p) - rings_(p) - folds(p) * .5, -ell(sx(p), (.062, 1.10, 2.95), (.038, .060, .060)), .02)
LEGS = {"fore": [(.56, 1.45, .72), (.64, .85, .86), (.62, .24, .78)], "hind": [(.56, 1.50, -1.10), (.70, .88, -1.02), (.66, .24, -1.26)]}; LR = {"fore": (.43, .34, .29), "hind": (.52, .36, .29)}
def leg(k):
    def f(p): q = sx(p); d = smin(rope(q, LEGS[k], LR[k], .10, 5), ell(q, (LEGS[k][2][0], .14, LEGS[k][2][2] + .08), (.35, .19, .38)), .12); return smax(d - folds(p) - .007 * np.sin(p[..., 1] * 26 + 2 * np.sin(p[..., 0] * 9)) * (p[..., 1] < .8), .012 - p[..., 1], .03)
    return f
fore, hind = leg("fore"), leg("hind")
tail = lambda p: rope(p, [(0, 2.0, -1.62), (0, 1.82, -1.86), (0, 1.55, -1.92)], [.15, .10, .05], .03, 5)
trunk = lambda p: smin(torso(p), tail(p), .08) - folds(p)
nail = lambda k: lambda p: least(*[(lambda q, x, z: smax(ell(q, (LEGS[k][2][0] + x, .10, LEGS[k][2][2] + z), (.115, .135, .12)), .012 - q[..., 1], .02))(sx(p), x, z) for x, z in ((-.21, .36), (0, .44), (.21, .36))])
def ears(p): q = tilt(sx(p), (.43, 2.38, 1.66), -.22, .62); return smax(ell(q, (0, .17, 0), (.215, .33, .090)), -ell(q, (0, .19, .10), (.155, .25, .090)), .03)
def ear_in(p): q = tilt(sx(p), (.43, 2.38, 1.66), -.22, .62); return np.maximum(np.abs(ell(q, (0, .19, .10), (.155, .25, .090))) - .008, ell(q, (0, .17, 0), (.21, .325, .085)))
def ear_rim(p): q = tilt(sx(p), (.43, 2.38, 1.66), -.22, .62); return np.maximum(ell(q, (0, .17, 0), (.230, .345, .103)), .25 - q[..., 1] - .4 * np.abs(q[..., 0]))
# a pale saddle paved like a promenade, in dark waves, and the pale dashes that young tapirs lose and this one kept
saddle_at = lambda p: most(np.abs(p[..., 2] + .52 + .08 * np.sin(p[..., 1] * 5)) - .70, p[..., 1] - 2.6)
saddle = paint(trunk, lambda p: saddle_at(p) + rough(p, .015, .6), .012)
waves = paint(trunk, lambda p: most(saddle_at(p) + .05, np.abs(every(p[..., 1] + .075 * np.sin(p[..., 2] * 9.5), .235)) - .050), .020)
def dashes(f, lo, hi, n, seed):
    g = np.random.default_rng(seed); S = [(V(*g.uniform(lo, hi)), g.uniform(.022, .040), g.uniform(.05, .12)) for _ in range(n)]
    return paint(f, lambda p: least(*[np.hypot(p[..., 1] - c[1] + .3 * (p[..., 2] - c[2]), np.maximum(np.abs(p[..., 2] - c[2]) - l, 0)) + 9. * (p[..., 0] * c[0] < 0) - r for c, r, l in S]), .012)
DA = [(dashes(trunk, (-1.0, 1.35, .45), (1.0, 2.5, 1.45), 34, 3)), dashes(head, (-.55, 1.8, 1.35), (.55, 2.4, 1.95), 12, 5)]
cheek = paint(head, lambda p: most(p[..., 1] - 1.70 - .10 * np.sin(p[..., 2] * 6) - .25 * (p[..., 2] - 2.2), p[..., 2] - 2.62, 1.55 - p[..., 2]) + rough(p, .010, .6), .026)
# old, tired eyes that look sideways and ahead
EC, EN = V(.415, 2.075, 2.235), unit(.80, .02, .60); ER = .150; ey = lambda p: sx(p) - EC
orb = lambda p: L(ey(p)) - ER
EU = unit(*(V(0, 1, 0) - EN * EN[1])); ES = np.cross(EU, EN)
def ring(r0, r1, out, u=0., s=0.): return lambda p: (lambda q: np.maximum(np.abs(L(q) - ER) - out, np.maximum(np.maximum((lambda r: np.maximum(r - r1, r0 - r))(np.hypot(q @ EU - u, q @ ES - s)), -(q @ EN)), 0 - p[..., 2])))(ey(p))
lid = lambda p: (lambda q: smax(np.abs(L(q) - ER - .022) - .022, (.040 - 1.5 * (q @ ES) ** 2 - q @ EU - .32 * (q @ ES)) * .9, .012))(ey(p))
lid_b = lambda p: (lambda q: smax(np.abs(L(q) - ER - .018) - .018, (q @ EU + .085 - 1.2 * (q @ ES) ** 2) * .9, .012))(ey(p))
tusk = lambda p: rope(p, [(-.36, 1.52, 2.36), (-.56, 1.50, 2.66), (-.70, 1.70, 2.90), (-.70, 2.02, 2.98)], [.10, .095, .070, .010], .02, 6)

# ---- the hill -----------------------------------------------------------
ZC = -.38; TIER = [(1.12, 2.52), (.88, 2.88), (.63, 3.24), (.38, 3.58)]; RX, RZ = 1.02, 1.36
def oval(p, s): x, z = p[..., 0] / RX, (p[..., 2] - ZC) / RZ; return (np.hypot(x, z) - s) * 1.1
SPLIT = lambda p: p[..., 0] - .17 - .07 * np.abs(every(p[..., 1] * 1.0 + p[..., 2] * .7, .5)) * 4 + .10 * np.sin(p[..., 2] * 4.0)
craggy = lambda p: rough(p, .030, .30) + rough(p, .012, .11)
def hill(side):
    def f(p):
        d = FAR(p)
        for i, (s, y) in enumerate(TIER): d = np.minimum(d, smax(oval(p, s) + craggy(p) + .10 * np.clip(p[..., 1] - y + .3, 0, .3) * (i > 0), most(p[..., 1] - y, (2.05 if i == 0 else TIER[i - 1][1] - .15) - p[..., 1]), .03))
        return smax(d, side * SPLIT(p) + .012, .012)
    return f
def turf(side):
    def f(p):
        d = FAR(p); w = .030 * np.sin(p[..., 0] * 23 + 1) * np.sin(p[..., 2] * 19) + .02 * np.sin(p[..., 0] * 41 + p[..., 2] * 37)
        for s, y in TIER: d = np.minimum(d, smax(oval(p, s + .035) + .6 * w, most(p[..., 1] - y - .030 - .3 * w, y - .055 - 2.2 * np.maximum(0, w) - p[..., 1]), .03))
        return smax(d, side * SPLIT(p) + .012, .012)
    return f
def soil(side):                                    # what the split shows: bands of earth that glow between
    return lambda p: np.maximum(hill(side)(p) - .012, most(-side * SPLIT(p) - .075, np.abs(every(p[..., 1] + .04 * np.sin(p[..., 2] * 6), .16)) - .036))
def height(x, z):
    r = np.hypot(x / RX, (z - ZC) / RZ); return next((y for s, y in reversed(TIER) if r < s - .01), TIER[0][1]) + .02

# ---- simple solids, with flat sides --------------------------------------
class Solid:
    def __init__(self): self.v, self.n, self.t, self.b = [], [], [], []
    def face(self, pts, bone):
        pts = np.array(pts, np.float32); n = np.cross(pts[1] - pts[0], pts[2] - pts[0]); n /= max(np.linalg.norm(n), 1e-9); k = sum(map(len, self.v))
        self.v.append(pts); self.n.append(np.tile(n, (len(pts), 1))); self.b += [bone] * len(pts); self.t += [(k, k + i, k + i + 1) for i in range(1, len(pts) - 1)]
    def done(self): return np.concatenate(self.v).astype(np.float32), np.concatenate(self.n).astype(np.float32), np.array(self.t), self.b
S = {}
def sol(k): return S.setdefault(k, Solid())
class Place:
    """A spot with a direction: x to the right, y up, z to the front."""
    def __init__(self, o, a, bone, s=1.): self.o, self.a, self.bone, self.s = V(*o), a, bone, s
    def __call__(self, x, y, z): c, s = np.cos(self.a), np.sin(self.a); return self.o + self.s * V(x * c + z * s, y, -x * s + z * c)
    def prism(self, k, prof, z0, z1):               # an outline in x, y (counter-clockwise from the front) drawn out along z
        A, B = [self(x, y, z1) for x, y in prof], [self(x, y, z0) for x, y in prof]; m = sol(k); m.face(A, self.bone); m.face(B[::-1], self.bone)
        for i in range(len(prof)): j = (i + 1) % len(prof); m.face([A[i], B[i], B[j], A[j]], self.bone)
    def box(self, k, x0, x1, y0, y1, z0, z1): self.prism(k, [(x0, y0), (x1, y0), (x1, y1), (x0, y1)], z0, z1)
    def spire(self, k, r, y0, y1, n=4, r1=0., turn_=np.pi / 4):
        A = [(np.sin(a) * r, np.cos(a) * r) for a in np.arange(n) * 2 * np.pi / n + turn_]; m = sol(k); f = r1 / r
        for i in range(n): (x, z), (u, w) = A[i], A[(i + 1) % n]; m.face([self(x, y0, z), self(u, y0, w), self(u * f, y1, w * f), self(x * f, y1, z * f)] if f else [self(x, y0, z), self(u, y0, w), self(0, y1, 0)], self.bone)
        if f: m.face([self(x * f, y1, z * f) for x, z in A], self.bone)
def window(P, x, y, w, h, z, lit): P.box("trim", x - w - .012, x + w + .012, y - h - .012, y + h + .012, z - .01, z + .008); P.box("lit" if lit else "dark", x - w, x + w, y - h, y + h, z, z + .012); P.box("trim", x - w - .02, x + w + .02, y - h - .028, y - h - .012, z, z + .026)
def house(P, w, h, d, k, floors, g):
    P.box("wall_" + k, -w, w, -.12, h, -d, d); P.box("trim", -w - .012, w + .012, h - .022, h + .006, -d - .012, d + .012); P.box("trim", -w - .004, -w + .026, -.05, h, d - .02, d + .008); P.box("trim", w - .026, w + .004, -.05, h, d - .02, d + .008)
    e, r = .035, h + .55 * w + .04
    if g.random() < .6:                             # the ridge runs along the street, or towards it with a curved gable
        m = [(-e - d, h - .01), (d + e, h - .01), (0, h + .55 * d + .03)]; Q = Place(P.o, P.a + np.pi / 2, P.bone, P.s); Q.prism("roof", [(-d - e, h - .015), (d + e, h - .015), (0, h + .62 * d)], -w - .02, w + .02); Q.box("ridge", -.014, .014, h + .62 * d - .018, h + .62 * d + .010, -w - .025, w + .025)
    else:
        P.prism("roof", [(-w - e, h - .015), (w + e, h - .015), (0, h + .62 * w)], -d - .02, d - .01); P.prism("wall_" + k, [(-w, h - .01), (w, h - .01), (w * .82, h + .10 * w + .02), (w * .55, h + .30 * w + .02), (w * .30, h + .62 * w + .03), (0, h + .74 * w + .03), (-w * .30, h + .62 * w + .03), (-w * .55, h + .30 * w + .02), (-w * .82, h + .10 * w + .02)], d - .02, d + .004); P.box("ridge", -.014, .014, h + .62 * w - .018, h + .62 * w + .010, -d - .025, d - .02)
    n = 2 if w < .17 else 3; fh = h / floors
    for f in range(floors):
        for i in range(n):
            x = (i - (n - 1) / 2) * 2 * w / n
            if f == 0 and i == n // 2: P.box("trim", x - .048, x + .048, -.02, .175, d - .01, d + .010); P.box("door_" + "ab"[g.integers(2)], x - .036, x + .036, -.02, .160, d, d + .015)
            else: window(P, x, f * fh + fh * .58, .028, .046, d, g.random() < .55)
            if f == floors - 1 and floors > 1 and i == n // 2: P.box("iron", x - .075, x + .075, f * fh + fh * .30, f * fh + fh * .32, d, d + .06); [P.box("iron", x + u - .004, x + u + .004, f * fh + fh * .30, f * fh + fh * .30 + .07, d + .05, d + .058) for u in np.linspace(-.07, .07, 6)]; P.box("iron", x - .075, x + .075, f * fh + fh * .30 + .066, f * fh + fh * .30 + .078, d + .048, d + .060)
    for sd in (-1, 1): Q = Place(P(sd * w, 0, 0), P.a + sd * np.pi / 2, P.bone); [window(Q, 0, f * fh + fh * .58, .028, .046, 0, g.random() < .5) for f in range(floors)]
def half(x, z, y=3.): return "hill_r" if SPLIT(V(x, y, z)[None])[0] < 0 else "hill_l"

COL = "abcdefg"; HS = []; g = np.random.default_rng(4)
for tier, (s0, n, off) in enumerate(((1.005, 17, .13), (.755, 13, .05), (.515, 8, .28))):
    for i in range(n):
        a = off + i * 2 * np.pi / n; x, z = RX * s0 * np.sin(a), ZC + RZ * s0 * np.cos(a); out = np.arctan2(np.sin(a) / RX, np.cos(a) / RZ)
        if abs(SPLIT(V(x, 3., z)[None])[0]) < .20 or (tier == 0 and i in (3, 11)) or (tier == 1 and i == 6): continue
        w = g.uniform(.135, .175); fl = int(g.integers(1, 4)) if tier < 2 else int(g.integers(1, 3)); fl = max(fl, 2 if i % 3 == 0 else 1); hs = .20 * fl + g.uniform(.03, .08)
        P = Place((x, TIER[tier][1], z), out + g.normal(0, .05), half(x, z)); house(P, w, hs, .115, COL[(i * 3 + tier * 2) % 7], fl, g); HS.append((P, w, hs, tier))
# the church on the top, with two towers
C = Place((-.14, TIER[3][1], ZC - .06), .10, "hill_r", .78)
C.box("wall_g", -.26, .26, -.15, .50, -.34, .22); C.prism("roof", [(-.29, .49), (.29, .49), (0, .70)], -.36, .20); C.prism("wall_g", [(-.17, .48), (.17, .48), (.15, .58), (.09, .62), (.05, .74), (0, .78), (-.05, .74), (-.09, .62), (-.15, .58)], .19, .235); C.box("stone", -.27, .27, .46, .49, .20, .245)
C.box("door_a", -.06, .06, 0, .20, .22, .240); C.box("stone", -.078, .078, 0, .225, .21, .232); [window(C, x, .34, .03, .055, .22, True) for x in (-.11, 0, .11)]
for sd in (-1, 1):
    T_ = Place(C(sd * .275, 0, .13), .10, "hill_r", .78); T_.box("wall_g", -.095, .095, -.15, .80, -.095, .095); [T_.box("stone", -.108, .108, y, y + .028, -.108, .108) for y in (.46, .60, .79)]; [T_.box("dark", -.035, .035, .64, .77, -.10 * k, .10 * k) for k in (1.02,)]; T_.box("gold", -.028, .028, .66, .72, -.105, .105); T_.spire("azul", .125, .815, .93, 8, .085, 0); T_.spire("azul", .085, .93, 1.02, 8, .03, 0); T_.spire("azul", .03, 1.02, 1.13, 8, 0, 0); T_.box("gold", -.012, .012, 1.10, 1.19, -.012, .012)
# stairs that climb the quarter, on both sides
def stairs(a0, a1, t0, t1, bone=None):
    n = 13
    for i in range(n):
        k = (i + .5) / n; a = a0 + (a1 - a0) * k; s = TIER[t1][0] + .055; y = TIER[t0][1] + (TIER[t1][1] - TIER[t0][1]) * (i + 1) / n; x, z = RX * s * np.sin(a), ZC + RZ * s * np.cos(a); P = Place((x, y, z), np.arctan2(np.sin(a) / RX, np.cos(a) / RZ), half(x, z)); P.box("stone", -.060, .060, -.36, .012, -.07, .075); P.box("azul_b", -.060, .060, -.030, .000, .070, .079)
for q in ((1.05, 1.45, 0, 1), (1.72, 2.12, 1, 2), (-1.45, -1.05, 0, 1), (-2.12, -1.72, 1, 2), (-.95, -.40, 2, 3)): stairs(*q)
# strings of little flags from roof to roof
for (A, wa, ha, ta), (B, wb, hb, tb) in zip(HS, HS[1:]):
    if ta != tb or A.bone != B.bone or g.random() < .25: continue
    a, b = A(.0, ha + .02, .16), B(0, hb + .02, .16)
    if np.linalg.norm(a - b) > .75: continue
    n = 9; q = [a + (b - a) * k / n - V(0, .12 * np.sin(np.pi * k / n), 0) for k in range(n + 1)]
    for i in range(n): u = (q[i + 1] - q[i]) * .72; m = sol("flag_" + "abc"[i % 3]); m.face([q[i], q[i] + u * .5 - V(0, .062, 0), q[i] + u], A.bone); m.face([q[i] + u, q[i] + u * .5 - V(0, .062, 0), q[i]], A.bone)
# the lift: an old white tower with ribs, on a collar of stone at the jaw, and its bridge to the upper town
E = Place((.80, 1.62, 1.72), .0, "head", .80); H_ = 2.62
E.box("deco", -.135, .135, 0, H_ - .14, -.135, .135); E.box("deco", -.165, .165, -.22, .10, -.165, .165); E.box("deco", -.115, .115, H_ - .14, H_, -.115, .115); E.box("deco", -.080, .080, H_, H_ + .10, -.080, .080)
for u in (-.125, -.045, .045, .125):
    E.box("rib", u - .014, u + .014, .10, H_ - .10, -.150, .150); E.box("rib", -.150, .150, .10, H_ - .10, u - .014, u + .014)
for y in (.10, H_ - .52, H_ - .16): E.box("rib", -.165, .165, y, y + .035, -.165, .165)
for y in np.arange(.22, H_ - .56, .155): E.box("lit" if (int(y * 100) // 15) % 3 else "dark", -.026, .026, y, y + .10, -.142, .142); E.box("dark" if (int(y * 100) // 15) % 4 else "lit", -.142, .142, y, y + .10, -.026, .026)
E.box("lit", -.140, .140, H_ - .46, H_ - .20, -.110, .110); E.box("lit", -.110, .110, H_ - .46, H_ - .20, -.140, .140); E.box("gold", -.010, .010, H_ + .10, H_ + .42, -.010, .010); E.spire("gold", .035, H_ + .24, H_ + .30, 6, .02)
BY = H_ - .54; E.box("deco", -.075, .075, BY, BY + .045, -.72, -.13); [E.box("rib", s * .075 - .008, s * .075 + .008, BY + .045, BY + .14, -.72, -.13) for s in (-1, 1)]; E.box("roof", -.095, .095, BY + .235, BY + .255, -.70, -.13)
for z in np.linspace(-.68, -.18, 5): [E.box("rib", s * .072 - .010, s * .072 + .010, BY, BY + .24, z - .010, z + .010) for s in (-1, 1)]
[E.box("rib", -.012, .012, BY - .10 - .10 * k, BY, -.20 - .10 * k, -.17 - .10 * k) for k in range(3)]
collar = lambda p: least(smax(smin(ell(p, (.80, 1.52, 1.72), (.25, .16, .25)), cap(p, (.38, 1.62, 1.80), (.80, 1.44, 1.72), .15, .17), .08), p[..., 1] - 1.60, .02), *[rope(p, [(.80 + .16 * np.cos(a), 1.50, 1.72 + .16 * np.sin(a)), (.80 + .20 * np.cos(a), 1.28, 1.72 + .2 * np.sin(a)), (.80 + .17 * np.cos(a + .4), 1.28 - .30 * abs(np.sin(a * 2.3 + 1)) - .08, 1.72 + .17 * np.sin(a + .4))], [.06, .04, .008], .02, 4) for a in np.arange(9) * .7]) + rough(p, .018, .25)

# ---- what grows on it ----------------------------------------------------
def palm(o, h, lean, a0, bone, g):
    o = V(*o); q = [o + V(lean[0] * k * k, h * k, lean[1] * k * k) for k in np.linspace(0, 1, 5)]; m = sol("bark")
    for i in range(4):
        r0, r1 = .026 - .003 * i, .023 - .003 * i; A = [(np.cos(a), np.sin(a)) for a in np.arange(6) * np.pi / 3]
        for j in range(6): (x, z), (u, w) = A[j], A[(j + 1) % 6]; m.face([q[i] + V(u * r0, 0, w * r0), q[i] + V(x * r0, 0, z * r0), q[i + 1] + V(x * r1, 0, z * r1), q[i + 1] + V(u * r1, 0, w * r1)], bone)
    for i in range(11):
        a = a0 + i * 2 * np.pi / 11 + g.normal(0, .1); d, s = V(np.cos(a), 0, np.sin(a)), V(-np.sin(a), 0, np.cos(a)); l = .30 * g.uniform(.85, 1.15); up = .13 if i % 2 else .05
        P = [q[4] + d * l * k + V(0, up * np.sin(k * 2.2) * 1.4 - .24 * k * k, 0) for k in np.linspace(0, 1, 5)]; W = [.012, .045, .050, .034, .002]; m2 = sol("palm_" + "ab"[i % 2])
        for j in range(4):
            for sg in (-1, 1): f = [P[j], P[j + 1], P[j + 1] + s * sg * W[j + 1] - V(0, .035, 0), P[j] + s * sg * W[j] - V(0, .025, 0)]; m2.face(f, bone); m2.face(f[::-1], bone)
for a, s, h in ((.42, 1.10, .62), (.75, .80, .55), (1.62, 1.12, .7), (2.35, 1.08, .6), (2.75, .84, .66), (3.5, 1.10, .7), (4.1, .82, .55), (4.72, 1.13, .62), (5.35, .60, .62), (5.9, 1.10, .66), (1.25, .60, .58), (3.1, .60, .7), (2.0, .58, .5)):
    x, z = RX * s * np.sin(a), ZC + RZ * s * np.cos(a); palm((x, height(x, z) - .04, z), h, (.16 * np.sin(a), .16 * np.cos(a)), a, half(x, z), g)
BU = [(RX * s * np.sin(a), ZC + RZ * s * np.cos(a), r) for a, s, r in zip(rng.uniform(0, 2 * np.pi, 46), np.repeat([1.12, .885, .64, .40], [18, 13, 9, 6]), rng.uniform(.055, .115, 46))]
BL_ = [(x + rng.normal(0, r * .8), height(x, z) + r * .4 + rng.normal(0, r * .3), z + rng.normal(0, r * .8), r * rng.uniform(.6, 1.)) for x, z, r in BU for _ in range(4)]
BL = [b for b in BL_ if abs(SPLIT(V(*b[:3])[None])[0]) > b[3] + .03]
TR = V(.52, 3.22, -.95)                             # a huge old tree on the right
crownb = [(TR[0] + x, TR[1] + y, TR[2] + z, r) for x, y, z, r in ((0, .82, 0, .30), (.26, .72, .10, .24), (-.22, .74, .12, .25), (.05, .70, -.28, .26), (.10, .98, .06, .22), (-.16, .92, -.12, .22), (.34, .60, -.16, .18), (.02, .66, .28, .20))]
bumps_ = lambda p: .022 * np.sin(p[..., 0] * 31) * np.sin(p[..., 1] * 29 + 1) * np.sin(p[..., 2] * 33 + 2) + .010 * np.sin(p[..., 0] * 63 + p[..., 1] * 57)
bush = lambda p: balls(p, BL) - bumps_(p); crown = lambda p: balls(p, crownb) - bumps_(p) * 1.6
bole = lambda p: least(rope(p, [at(TR), at(TR + V(-.03, .30, .02)), at(TR + V(.02, .65, 0))], [.10, .07, .06], .03, 5), *[rope(p, [at(TR + V(0, .12, 0)), at(TR + V(.12 * np.cos(a), .02, .12 * np.sin(a))), at(TR + V(.24 * np.cos(a), -.04, .24 * np.sin(a)))], [.05, .035, .015], .02, 4) for a in np.arange(5) * 1.26])
def mane(p):                                        # its mane is tall grass, from the brow to the hill
    d = FAR(p); G = np.random.default_rng(8)
    for z in np.linspace(.98, 2.18, 21):
        for x in (-.07, 0, .07): y = 2.50 + .10 * np.sin((z - .9) * 1.4) - .30 * max(0, z - 1.9) ** 1.2 - (z > 2.) * .05; h = G.uniform(.18, .32); d = np.minimum(d, rope(p, [(x, y - .12, z), (x * 1.6, y + h * .6, z - .04), (x * 2.6 + G.normal(0, .04), y + h, z - .16)], [.045, .036, .004], .01, 3))
    return d
VI = []
for a in np.linspace(0, 2 * np.pi, 34)[:-1]:
    a = a + rng.normal(0, .05); l = rng.uniform(.25, .95); VI.append((a, l))
def hang(a, k, l):                                  # vines hang over the edge and follow the flank
    y = 2.50 - l * k; s = 1.17; x, z = RX * s * np.sin(a), ZC + RZ * s * np.cos(a); c = V(0, y, ZC); d = V(x, 0, z - ZC); lo, hi = .2, 1.3
    for _ in range(18): m = (lo + hi) / 2; lo, hi = (m, hi) if trunk((c + d * m)[None])[0] < .03 else (lo, m)
    return c + d * max(lo, (1.0 if k < .12 else 0.)) + V(.02 * np.sin(k * 9 + a * 5), 0, .03 * np.sin(k * 7 + a * 3))
VP = [([at(hang(a, k, l)) for k in np.linspace(0, 1, 6)], a, half(*(lambda c: (c[0], c[2]))(hang(a, 0, l)))) for a, l in VI if not (abs(np.sin(a) - .12) < .42)]
VP = [x for x in VP if all(abs(SPLIT(V(*c)[None])[0]) > .16 for c in x[0])]
def vines(p):
    d = FAR(p)
    for pts, a, _ in VP: d = np.minimum(d, chain(p, pts, [.034, .030, .026, .024, .020, .008], .01))
    return d
def leaves(p):
    d = FAR(p); G = np.random.default_rng(2)
    for pts, a, _ in VP:
        for c in smooth(pts, 3)[1:]: o = V(np.sin(a), 0, np.cos(a)); t = V(np.cos(a), 0, -np.sin(a)) * G.choice((-1, 1)); q = p - V(*c) - o * .02 - t * .035; d = np.minimum(d, ell(np.stack([q @ t, q[..., 1] + .4 * (q @ t), q @ o], -1), (0, 0, 0), (.062, .042, .026)))
    return d
def vine_skin(v): x = SPLIT(v) > 0; return {"hill_l": x * 1., "hill_r": 1. - x}
def falls(p):                                       # a stream that leaves the upper town and runs down its side
    a = 4.36; q = [V(RX * s * np.sin(a), y, ZC + RZ * s * np.cos(a)) for s, y in ((.60, 3.28), (.67, 3.24), (.70, 2.95), (.86, 2.91), (.93, 2.87), (.96, 2.60), (1.10, 2.56), (1.20, 2.48), (1.23, 2.15), (1.24, 1.60), (1.25, .95), (1.25, .02))]
    return rope(p, [at(c) for c in q], [.05, .06, .06, .06, .06, .065, .07, .075, .08, .09, .11, .16], .02, 4) - .010 * np.sin(p[..., 1] * 40 + np.arctan2(p[..., 0], p[..., 2]) * 60)

# ---- what is inside -------------------------------------------------------
K = V(0, 3.45, ZC)                                  # the core and the layers of earth that turn round it
core = lambda p: L(p - K) - .40
well = lambda p: ell(p, (0, 2.52, ZC), (.66, .10, .95)) - rough(p, .02, .2)         # the light under the hill
pupil = lambda p: smax(np.abs(L(p - K) - .405) - .012, np.hypot((p[..., 0] - K[0]) / .075, (p[..., 1] - K[1]) / .28) * .075 - .075 + 9 * (p[..., 2] < K[2]), .004)
def cube(p):                                        # the frame of a cube: the sign of the kingdom, of solid ground
    q = np.abs(p - K); e = .50; s = np.sort(np.abs(q - e), -1); return np.maximum(np.hypot(s[..., 0], s[..., 1]) - .026, q.max(-1) - e - .02)
def layer(r, w, h, n, seed, tiltx, tiltz):
    G = np.random.default_rng(seed); cut = np.sort(G.uniform(0, 2 * np.pi, n)); wide = G.uniform(.015, .055, n)
    def f(p):
        q = tilt(p, at(K), tiltx, tiltz); R = np.hypot(q[..., 0], q[..., 2]); a = np.arctan2(q[..., 0], q[..., 2]) % (2 * np.pi); gap = most(*[wd - np.abs((a - c + np.pi) % (2 * np.pi) - np.pi) for c, wd in zip(cut, wide)]) * r
        return smax(smax(np.abs(R - r) - w, np.abs(q[..., 1]) - h, .02) + rough(p, .018, .16), gap, .02)
    return f
LAY = [("lay_a", .88, .045, .07, 4, .22, .50), ("lay_b", 1.08, .075, .045, 5, -.20, -.55), ("lay_c", 1.36, .110, .045, 6, .16, .12), ("lay_d", 1.66, .120, .035, 7, -.10, -.12)]
lamps = lambda p: balls(p, [at(K + V(np.sin(a) * 1.22, np.cos(a) * 1.22 + .10, -.55)) for a in np.arange(10) * np.pi / 5], .085)       # ten lights, one for each aspect
halo = lambda p: (lambda q: (lambda R, a: np.minimum(np.hypot(R - 1.22, q[..., 2] + .55) - .020, np.hypot(R - 1.36 - .05 * np.cos(a * 10), q[..., 2] + .55) - .012))(np.hypot(q[..., 0], q[..., 1] - .10), np.arctan2(q[..., 0], q[..., 1] - .10) + np.pi / 5 * 0))(p - K)
CR = [[(.55, 2.35, .9), (.90, 2.0, .7), (.98, 1.6, .5), (.90, 1.2, .55)], [(.7, 2.3, -.2), (1.0, 1.9, -.3), (1.02, 1.5, -.15), (.85, 1.1, -.3)], [(.6, 2.3, -1.2), (.85, 1.9, -1.25), (.80, 1.5, -1.45)], [(.35, 2.45, 1.4), (.55, 2.15, 1.5), (.50, 1.8, 1.6)]]
def cracks(p): q = sx(p); d = least(*[rope(q, c, [.045] * (len(c) - 1) + [.005], .01, 4) for c in CR]) + .05 * np.sin(p[..., 1] * 23) * .3 + .012 * np.sin(p[..., 2] * 40); return np.maximum(np.abs(trunk(p)) - .024, d - .06)

BONES = [("root", None, (0, 0, 0)), ("body", 0, (0, 1.6, -.2)), ("head", 1, (0, 2.0, 1.45)), ("jaw", 2, (0, 1.55, 1.85)), ("nose_a", 2, SN[1]), ("nose_b", 4, SN[2]), ("ear_l", 2, (.36, 2.36, 1.62)), ("ear_r", 2, (-.36, 2.36, 1.62)), ("lid_l", 2, at(EC)), ("lid_r", 2, at(EC * V(-1, 1, 1))), ("tail_1", 1, (0, 2.0, -1.62)), ("hill_l", 1, (.3, 2.4, ZC)), ("hill_r", 1, (-.3, 2.4, ZC)), ("core", 1, at(K)), ("halo", 1, at(K))] + [(n, 1, at(K)) for n, *_ in LAY]
for k in ("fore", "hind"):
    for s, m in (("l", 1), ("r", -1)): x, y, z = LEGS[k][0]; BONES.append((f"{k}_{s}", 1, (x * m, y, z))); x, y, z = LEGS[k][1]; BONES.append((f"{k}_low_{s}", len(BONES) - 1, (x * m, y, z)))
def leg_skin(k): return lambda v: (lambda up, l, r: {f"{k}_{s}": up * w for s, w in (("l", l), ("r", r))} | {f"{k}_low_{s}": (1 - up) * w for s, w in (("l", l), ("r", r))})(ss(.65, 1.05, v[:, 1]), 1. * (v[:, 0] > 0), 1. * (v[:, 0] <= 0))
def head_skin(v): a, b = ss(2.50, 2.75, v[:, 2]) * (v[:, 1] < 2.2), ss(1.60, 1.30, v[:, 1]) * (v[:, 2] > 2.7); n = ss(1.35, 1.75, v[:, 2]); return {"head": n * (1 - a), "nose_a": a * (1 - b), "nose_b": a * b, "body": 1 - n}
def body_skin(v): h, t = ss(1.10, 1.70, v[:, 2]), ss(-1.68, -1.82, v[:, 2]); return {"head": h, "tail_1": t, "body": 1 - h - t}
mane_skin = lambda v: (lambda h: {"head": h, "body": 1 - h})(ss(1.10, 1.70, v[:, 2]))

def build():
    B, Hd, Hl = ((-1.15, .75, -2.05), (1.15, 2.85, 2.30)), ((-.70, .65, 1.10), (.70, 2.70, 3.30)), ((-1.35, 1.95, -2.05), (1.35, 3.68, 1.28)); LG = lambda k: ((-1.20, -.02, LEGS[k][2][2] - .55), (1.20, 2.05, LEGS[k][2][2] + .70)); CO = lambda r: (at(K - r), at(K + r)); EB = ((-.66, 1.85, 1.98), (.66, 2.32, 2.46))
    P = {"hide": (trunk, *B, .034, body_skin), "hide_b": (head, *Hd, .024, head_skin), "hide_c": (jaw_, (-.40, 1.20, 1.55), (.40, 1.70, 2.80), .024, "jaw"), "hide_d": (fore, *LG("fore"), .030, leg_skin("fore")), "hide_e": (hind, *LG("hind"), .030, leg_skin("hind")), "nail": (nail("fore"), *LG("fore"), .020, leg_skin("fore")), "nail_b": (nail("hind"), *LG("hind"), .020, leg_skin("hind")),
        "hide_f": (ears, (-1.05, 2.15, 1.35), (1.05, 3.00, 1.95), .018, "ear_"), "inner": (ear_in, (-1.05, 2.15, 1.35), (1.05, 3.00, 1.95), .014, "ear_"), "rim": (ear_rim, (-1.05, 2.15, 1.35), (1.05, 3.00, 1.95), .016, "ear_"),
        "saddle": (saddle, *B, .024, body_skin), "wave": (waves, *B, .020, body_skin), "dash": (DA[0], *B, .018, body_skin), "dash_b": (DA[1], *Hd, .016, head_skin),
        "orb": (orb, *EB, .012, "head"), "iris": (ring(-1, .098, .006), *EB, .008, "head"), "iris_b": (ring(-1, .080, .010), *EB, .008, "head"), "pupil": (ring(-1, .045, .015), *EB, .007, "head"), "glint": (ring(-1, .022, .020, .042, -.035), *EB, .006, "head"), "lid": (lid, *EB, .010, "lid_"), "lid_b": (lid_b, *EB, .010, "head"),
        "tusk": (tusk, (-.90, 1.35, 2.20), (-.20, 2.10, 3.10), .018, "head"), "collar": (collar, (.15, .75, 1.35), (1.15, 1.75, 2.10), .018, "head"), "mane": (mane, (-.35, 2.10, .80), (.35, 2.95, 2.25), .013, mane_skin),
        "rock_l": (hill(-1), *Hl, .026, "hill_l"), "rock_r": (hill(1), *Hl, .026, "hill_r"), "turf_l": (turf(-1), *Hl, .024, "hill_l"), "turf_r": (turf(1), *Hl, .024, "hill_r"), "vein_l": (soil(-1), *Hl, .022, "hill_l"), "vein_r": (soil(1), *Hl, .022, "hill_r"),
        "bush": (bush, (-1.40, 2.35, -2.10), (1.40, 3.95, 1.35), .022, vine_skin), "crown": (crown, (-.10, 3.60, -1.60), (1.25, 4.60, -.30), .022, "hill_l"), "bole": (bole, (.15, 3.05, -1.35), (.90, 4.0, -.55), .018, "hill_l"), "vine": (vines, (-1.40, 1.40, -2.10), (1.40, 2.65, 1.35), .016, vine_skin), "leaf": (leaves, (-1.45, 1.35, -2.15), (1.45, 2.65, 1.40), .018, vine_skin), "falls": (falls, (-1.45, .0, -1.4), (-.4, 3.40, -.3), .022, "hill_r"),
        "core": (core, *CO(.46), .022, "core"), "slit": (pupil, *CO(.46), .009, "core"), "well": (well, (-.8, 2.35, -1.45), (.8, 2.68, .70), .024, "body"), "cheek": (cheek, *Hd, .020, head_skin), "cube": (cube, *CO(.58), .014, "core"), "lamp": (lamps, *CO(1.5), .020, "halo"), "halo": (halo, *CO(1.5), .012, "halo"), "crack": (cracks, *B, .018, body_skin)}
    for n, r, w, h, k, a, b in LAY: P[n] = (layer(r, w, h, k, len(n) + int(r * 100), a, b), *CO(r + .45), .024, n)
    return P

ITEMS = []
def one(i):                                         # shapes are functions, so each worker inherits them and gets a number
    k, (f, lo, hi, h, _) = ITEMS[i]; return k, thin(f, mesh(f, lo, hi, h), .30)
def weights(part, v):
    W = np.zeros((len(v), len(BONES)), np.float32); b = BIND[part]
    if isinstance(b, list): W[np.arange(len(v)), [NAMES.index(n) for n in b]] = 1
    else:
        if callable(b): b = b(v)
        elif b.endswith("_"): l = 1. * (v[:, 0] > 0); b = {b + "l": l, b + "r": 1 - l}
        else: b = {b: 1.}
        for bone, w in b.items(): W[:, NAMES.index(bone)] += w
    o = np.argsort(-W, 1)[:, :4]; w = np.take_along_axis(W, o, 1); return o.astype(np.uint8), (w / np.maximum(w.sum(1, keepdims=True), 1e-6)).astype(np.float32)
NAMES = [b[0] for b in BONES]; BIND = {}
if __name__ == "__main__":
    import multiprocessing as mp
    P = build(); ITEMS[:] = P.items()
    with mp.get_context("fork").Pool(4) as pool: got = dict(pool.imap_unordered(one, range(len(ITEMS)), 1))
    made = {k: got[k] for k in P}; BIND.update({k: x[4] for k, x in P.items()})
    for k in ("bush", "vine", "leaf"): v, n, t = made[k]; side = SPLIT(v)[t] > 0; made[k] = v, n, t[side.all(1) | ~side.any(1)]       # nothing may span the split, or it stretches when the hill opens
    for k, m in S.items(): v, n, t, b = m.done(); made["b_" + k] = (v, n, t); BIND["b_" + k] = b
    for k, m in sorted(made.items(), key=lambda x: -len(x[1][2]))[:12]: print(k, len(m[2]))
    write_glb(OUT / "ladeira.glb", "Ladeira", made, BONES, weights)

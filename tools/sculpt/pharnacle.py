"""Sculpts Pharnacle, the guardian of the drowned seaside town: a giant old hermit crab that lives in the lighthouse and still keeps its light.
Writes godot/showcase/pharnacle.glb with a face sheet.
Usage: python tools/sculpt/pharnacle.py
"""
from ruined import crackle, rough
from seaside import *

# ---- the crab ----------------------------------------------------------
shell_ = lambda p: smin(ell(p, (0, 1.05, .30), (.82, .46, .62)), ell(p, (0, 1.08, .66), (.56, .36, .42)), .12)
def bumps(p): return .012 * np.maximum(0, np.sin(p[..., 0] * 19) * np.sin(p[..., 1] * 21 + 1) * np.sin(p[..., 2] * 20 + 2))
EYE = V(.285, 1.80, 1.02); balls = lambda p: L(sx(p) - EYE) - .195
stalks = lambda p: chain(sx(p), [(.225, 1.28, .78), (.250, 1.50, .90), (.285, 1.72, .99)], [.120, .080, .105], .04)
face_ = lambda p: smin(balls(p), stalks(p), .03)
HIPS = [(.60, .98, .30), (.64, .95, -.02), (.58, .92, -.34)]; KNEE = [(1.22, 1.26, .62), (1.42, 1.32, -.04), (1.22, 1.24, -.76)]; SHIN = [(1.62, .62, .88), (1.92, .62, -.06), (1.60, .60, -1.12)]; TIP = [(1.72, .0, .98), (2.08, .0, -.06), (1.70, .0, -1.28)]
def legs(p): q = sx(p); return np.minimum.reduce([smin(chain(q, [HIPS[i], KNEE[i]], [.150, .165], .02), chain(q, [KNEE[i], SHIN[i], TIP[i]], [.150, .110, .012], .03), .03) for i in range(3)]) - bumps(p)
def bands(p):                                      # pale rings on the shins
    q = sx(p); out = FAR(p)
    for i in range(3): a, b = V(*KNEE[i]), V(*SHIN[i]); t = (b - a) / np.linalg.norm(b - a); s = (q - a) @ t; out = np.minimum(out, np.maximum(np.minimum(np.abs(s - .30) - .040, np.abs(s - .42) - .022), L(q - (a + b) / 2) - .42))
    return np.maximum(np.abs(legs(p)) - .011, out)
toes = lambda p: np.maximum(legs(p) - .008, p[..., 1] - .30 - .03 * np.sin(p[..., 0] * 40))
def leg_skin(v):
    m = np.stack([chain(sx(v), [HIPS[i], KNEE[i], SHIN[i], TIP[i]], [.15, .15, .10, .02], .02) for i in range(3)]); k = m.argmin(0)
    return {f"step_{i}{s}": ((k == i) & ((v[:, 0] > 0) == (s == "l"))) * 1. for i in range(3) for s in "lr"}
# the great claw, and the small one that carries a lamp
arm_l = lambda p: smin(chain(p, [(.56, .92, .66), (1.10, .72, .98), (1.16, .86, 1.28)], [.180, .190, .210], .05), ell(p, (1.08, .98, 1.56), (.350, .430, .420)), .10); fix_l = lambda p: rope(p, [(1.05, .78, 1.72), (.98, .62, 2.06), (.74, .72, 2.40), (.62, .86, 2.50)], [.270, .200, .110, .012], .05, 6)
great = lambda p: smin(arm_l(p), fix_l(p), .10) - bumps(p); thumb = lambda p: rope(p, [(1.06, 1.22, 1.72), (1.00, 1.42, 2.04), (.78, 1.36, 2.38), (.62, 1.14, 2.52)], [.230, .200, .120, .012], .05, 6) - bumps(p)
teeth = lambda pts, r: (lambda p: np.minimum.reduce([ell(p, c, (r * k, r * k, r * k * 1.2)) for c, k in pts])); teeth_a = teeth([((.99, .86, 1.98), 1.), ((.92, .82, 2.14), .9), ((.82, .82, 2.27), .75), ((.73, .85, 2.38), .6)], .070); teeth_b = teeth([((1.00, 1.20, 2.00), 1.), ((.92, 1.20, 2.16), .85), ((.80, 1.19, 2.31), .7)], .066)
tip_l = lambda p: np.maximum(fix_l(p) - .010, 2.22 - p[..., 2] - .03 * np.sin(p[..., 0] * 40)); tip_b = lambda p: np.maximum(thumb(p) - .010, 2.20 - p[..., 2] - .03 * np.sin(p[..., 0] * 40))
small = lambda p: smin(smin(chain(p, [(-.56, .92, .66), (-1.05, .74, .98), (-1.08, .98, 1.26)], [.160, .150, .150], .05), ell(p, (-1.02, 1.12, 1.46), (.185, .200, .230)), .08), np.minimum(rope(p, [(-1.00, 1.05, 1.58), (-.96, 1.00, 1.78), (-.92, 1.10, 1.94)], [.110, .085, .015], .03, 5), rope(p, [(-1.00, 1.24, 1.58), (-.96, 1.32, 1.78), (-.92, 1.16, 1.95)], [.110, .085, .015], .03, 5)), .05) - bumps(p) * .6
LC = (-.94, 1.86); lr = lambda p: np.hypot(p[..., 0] - LC[0], p[..., 2] - LC[1])
lamp_f = lambda p: np.minimum.reduce([smax(lr(p) - np.interp(p[..., 1], [.80, .84, .92], [.150, .130, .035]).astype(np.float32), np.abs(p[..., 1] - .86) - .060, .008), smax(lr(p) - .145, np.abs(p[..., 1] - .475) - .035, .010), np.minimum.reduce([cap(p, (LC[0] + .125 * np.cos(a), .48, LC[1] + .125 * np.sin(a)), (LC[0] + .125 * np.cos(a), .82, LC[1] + .125 * np.sin(a)), .013, .013) for a in np.arange(4) * np.pi / 2 + .5]), np.hypot(np.hypot(p[..., 0] - LC[0], p[..., 1] - .99) - .085, p[..., 2] - LC[1]) - .014])
lamp_g = lambda p: ell(p, (LC[0], .640, LC[1]), (.090, .140, .090))
# an old keeper's face: a beard of sea foam, a moustache that curls and heavy brows
BR = [(x, l, w) for x, l, w in ((0, .78, .100), (.13, .72, .095), (-.13, .74, .095), (.26, .60, .088), (-.26, .62, .088), (.38, .44, .075), (-.38, .42, .075), (.06, .60, .090), (-.07, .58, .090), (.20, .50, .085), (-.20, .52, .085))]
def beard(p):
    d = FAR(p)
    for i, (x, l, w) in enumerate(BR): z = 1.03 - .9 * x * x + (.05 if i > 6 else 0); d = smin(d, rope(p, [(x, 1.04, z - .06), (x * 1.12, 1.02 - l * .45, z + .07), (x * 1.0 + .05 * np.sin(i * 2.3), 1.02 - l * .82, z + .03), (x * 1.0 + .10 * np.sin(i * 2.3), 1.03 - l, z + .10)], [w * .9, w, w * .62, .010], .02, 5), .018)
    return d
stache = lambda p: rope(sx(p), [(.03, 1.13, 1.12), (.20, 1.06, 1.14), (.42, 1.02, 1.05), (.60, 1.12, .97), (.60, 1.25, .97), (.51, 1.25, 1.00)], [.085, .100, .085, .055, .034, .012], .02, 6)
brow = lambda p: rope(sx(p), [(.13, 1.965, 1.130), (.26, 2.020, 1.150), (.42, 1.965, 1.080), (.52, 1.840, 1.010)], [.040, .062, .050, .008], .02, 6)
feel = lambda p: rope(sx(p), [(.12, 1.25, .98), (.34, 1.42, 1.42), (.70, 1.72, 1.70), (1.10, 1.72, 1.82), (1.32, 1.52, 1.86)], [.036, .028, .022, .016, .006], .02, 6)
spots = lambda p: np.maximum(np.abs(shell_(p) - bumps(p)) - .012, np.minimum.reduce([L((sx(p) - V(x, 0, z)) * V(1, 0, 1)) - r + rough(p, .012, .5) for x, z, r in ((.34, .62, .085), (.52, .46, .060), (.18, .86, .045), (.60, .66, .040), (.44, .84, .036))]) + np.where(p[..., 1] < 1.1, 9., 0))
under = lambda p: np.maximum(np.abs(shell_(p) - bumps(p)) - .010, p[..., 1] - .92 - .03 * np.cos(p[..., 0] * 9))

# ---- the lighthouse ----------------------------------------------------
BASE = V(0, .80, -.62); q_ = lambda p: tilt(p, BASE, -.17, .10)            # it leans back and a little to the side
PY, PR = [-.35, .0, .28, .60, 1.20, 2.20, 2.86, 2.95], [1.02, 1.06, .96, .86, .755, .610, .545, .600]; ang = lambda q: np.arctan2(q[..., 0], q[..., 2]); rad = lambda q: np.hypot(q[..., 0], q[..., 2]); wall = lambda q: (rad(q) - np.interp(q[..., 1], PY, PR).astype(np.float32)) * .95
den = lambda p: smin(shell_(p), ell(p, (0, 1.0, .75), (.86, .52, .55)), .1) - .055
GR = [(.62, .95, .30), (-.55, 1.62, .27), (2.60, 1.10, .34), (-2.30, .75, .30), (1.75, 2.10, .24), (-1.35, 2.42, .17), (3.05, 2.05, .22)]        # where the plaster has come off: angle, height, size
def bare(q): a = ang(q); return np.minimum.reduce([np.hypot(((a - t + np.pi) % (2 * np.pi) - np.pi) * .75, (q[..., 1] - y) * 1.15) - r for t, y, r in GR]) + rough(q, .035, .32)
web = crackle(9, 60, (-1.0, .2, -1.0), (1.0, 2.9, 1.0), .0075); split = lambda q: np.maximum(web(q), .05 * np.sin(ang(q) * 2 + q[..., 1] * 2.2) + .012)
tower = lambda p: (lambda q: smax(smax(smax(wall(q), np.maximum(-.02 - q[..., 1], q[..., 1] - 2.93), .02), -np.maximum(np.minimum(bare(q), split(q)), -.035 - wall(q)), .008), -den(p), .02))(q_(p))
helix = lambda q: (np.abs(((q[..., 1] / 1.02 + ang(q) / (2 * np.pi)) % 1) - .5) - .25) * .95
stripe = lambda p: (lambda q: np.maximum.reduce([np.abs(wall(q) - .006) - .014, helix(q), .30 - q[..., 1], q[..., 1] - 2.86, .012 - np.minimum(bare(q), split(q)), .02 - den(p)]))(q_(p))
def bricks(p):                                     # the wall under the plaster
    q = q_(p); a, y = ang(q) * .80, q[..., 1]; row = np.floor(y / .105); u = ((a / .230 + .5 * (row % 2)) % 1 - .5) * .230; v = (y / .105 % 1 - .5) * .105; gap = np.maximum(np.abs(u) - .102, np.abs(v) - .041)
    return smax(np.maximum(wall(q) + .012, gap), np.maximum.reduce([bare(q) - .02, .08 - y, y - 2.86, -.12 - wall(q), .02 - den(p)]), .008)
mortar = lambda p: (lambda q: np.maximum.reduce([wall(q) + .026, -.10 - wall(q), np.minimum(bare(q), split(q)) - .02, .02 - q[..., 1], q[..., 1] - 2.88, .02 - den(p)]))(q_(p))
rock = lambda p: (lambda q: smax(smax(wall(q) - .10 + .045 * np.sin(ang(q) * 5 + 1) + rough(p, .040, .16), np.abs(q[..., 1] - .02) - .24 - .07 * np.sin(ang(q) * 4 + 2), .06), -den(p) + .01, .03))(q_(p))
# gallery, lantern room and roof
deck = lambda p: (lambda q: np.minimum.reduce([smax(rad(q) - .80, np.abs(q[..., 1] - 2.985) - .040, .012), smax(rad(q) - .70 + .4 * np.clip(2.95 - q[..., 1], 0, 1), np.abs(q[..., 1] - 2.90) - .05, .01), smax(rad(q) - .45, np.abs(q[..., 1] - 3.07) - .06, .01)]))(q_(p))
def around(q, n, r, off=0.): a = ang(q) + off; k = (a / (2 * np.pi / n) + .5) % 1 - .5; t = k * 2 * np.pi / n; R = rad(q); return np.hypot(R * np.cos(t) - r, R * np.sin(t))
rail = lambda p: (lambda q: np.minimum.reduce([np.maximum(around(q, 14, .745) - .015, np.abs(q[..., 1] - 3.16) - .16), np.hypot(rad(q) - .745, q[..., 1] - 3.32) - .022, np.hypot(rad(q) - .745, q[..., 1] - 3.17) - .013]))(q_(p))
room = lambda p: (lambda q: np.maximum(np.abs(rad(q) - .385) - .012, np.abs(q[..., 1] - 3.42) - .30))(q_(p))
frame = lambda p: (lambda q: np.minimum.reduce([np.maximum(around(q, 8, .392) - .022, np.abs(q[..., 1] - 3.42) - .31), np.hypot(rad(q) - .392, q[..., 1] - 3.14) - .030, np.hypot(rad(q) - .392, q[..., 1] - 3.70) - .034, np.hypot(rad(q) - .392, q[..., 1] - 3.42) - .014]))(q_(p))
light = lambda p: (lambda q: np.minimum(ell(q, (0, 3.42, 0), (.200, .215, .200)), cap(q, (0, 3.10, 0), (0, 3.25, 0), .07, .07)))(q_(p))
roof = lambda p: (lambda q: smax((rad(q) - np.interp(q[..., 1], [3.70, 3.74, 3.84, 3.97, 4.07, 4.12], [.520, .515, .400, .225, .090, .050]).astype(np.float32)) * .75 - .012 * np.maximum(0, np.cos(ang(q) * 8)) ** 6, np.maximum(3.70 - q[..., 1], q[..., 1] - 4.12), .015))(q_(p))
vane = lambda p: (lambda q: np.minimum.reduce([L(q - V(0, 4.17, 0)) - .060, cap(q, (0, 4.17, 0), (0, 4.62, 0), .016, .010), cap(q, (-.22, 4.42, 0), (.24, 4.42, 0), .012, .012), smax(np.minimum(ell(q, (.03, 4.50, 0), (.150, .062, .5)), np.maximum(np.abs(q[..., 1] - 4.50) - .3 * (-q[..., 0] - .08), np.maximum(-.21 - q[..., 0], q[..., 0] + .08))), np.abs(q[..., 2]) - .016, .004)]))(q_(p))
# windows, a door above the crab's head, and what the sea left on it
def on_wall(q, a, y): r = np.interp(y, PY, PR); t = (ang(q) - a + np.pi) % (2 * np.pi) - np.pi; return t * r, q[..., 1] - y, wall(q)
arch = lambda u, v, w, h: np.where(v > h - w, np.hypot(u, v - h + w) - w, np.maximum(np.abs(u) - w, -h - v))
WN = [(-.50, 1.32), (.62, 2.30), (2.20, 1.62), (-2.05, 1.95), (-.22, 2.42)]; DOOR = (.20, .98)
pane = lambda p: (lambda q: np.minimum.reduce([(lambda u, v, d: np.maximum(np.abs(d) - .022, arch(u, v, .080, .135)))(*on_wall(q, *w)) for w in WN]))(q_(p))
sill = lambda p: (lambda q: np.minimum.reduce([(lambda u, v, d: np.minimum.reduce([smax(np.abs(d - .012) - .034, np.abs(arch(u, v, .100, .158)) - .024, .008), np.maximum(np.abs(d - .02) - .012, np.minimum(np.abs(u) - .010, np.abs(v) - .010) + 9 * (arch(u, v, .09, .145) > 0)), smax(np.maximum(np.abs(d - .035) - .045, np.abs(u) - .150), np.abs(v + .180) - .024, .008)]))(*on_wall(q, *w)) for w in WN]))(q_(p))
door = lambda p: (lambda u, v, d: np.maximum(np.abs(d) - .030 + .010 * (np.abs(((u / .072) % 1) - .5) > .42), arch(u, v, .165, .270)))(*on_wall(q_(p), *DOOR)); jamb = lambda p: (lambda u, v, d: np.minimum(smax(np.abs(d - .015) - .045, np.maximum(np.abs(arch(u, v, .190, .295)) - .030, -.27 - v), .010), smax(np.maximum(np.abs(d - .07) - .09, np.abs(u) - .250), np.abs(v + .295) - .030, .010)))(*on_wall(q_(p), *DOOR)); knob = lambda p: (lambda u, v, d: L(np.stack([u - .105, v + .02, d - .045], -1)) - .024)(*on_wall(q_(p), *DOOR))
rng = np.random.default_rng(12); unq = lambda a, y, o=0.: (lambda r: V(r * np.sin(a), y, r * np.cos(a)))(np.interp(y, PY, PR) + o)
def world_(c):                                     # from the leaning tower's own space back to the world
    y0, x0 = c[1], c[0]; a, b = .10, -.17; x, y1 = x0 * np.cos(a) - y0 * np.sin(a), x0 * np.sin(a) + y0 * np.cos(a); y, z = y1 * np.cos(b) - c[2] * np.sin(b), y1 * np.sin(b) + c[2] * np.cos(b); return V(x, y, z) + BASE
BC = []                                            # barnacles: place, direction, size
for a0, y0, n in ((.95, .28, 9), (-1.05, .32, 9), (2.4, .35, 8), (-2.5, .40, 8), (1.5, .75, 6), (-1.6, .95, 6), (3.1, .8, 5), (-.75, 1.05, 4)):
    for _ in range(n): a, y = a0 + rng.normal(0, .20), y0 + rng.normal(0, .12); o = .07 if y < .28 else .0; BC.append((world_(unq(a, max(y, .05), o)), world_(unq(a, max(y, .05), o + 1)) - world_(unq(a, max(y, .05), o)), rng.uniform(.040, .085)))
CB_ = [(V(1.24, 1.30, 1.42), V(.6, .75, -.25), .085), (V(1.36, 1.16, 1.50), V(.9, .4, -.1), .070), (V(1.14, 1.40, 1.52), V(.2, .97, 0), .055), (V(1.40, 1.02, 1.62), V(.95, .1, .1), .060), (V(1.31, 1.24, 1.60), V(.7, .7, .1), .045)]
def barn(L_, hole):
    def f(p):
        d = FAR(p)
        for c, n, s in L_:
            near = L(p - c) < s * 2.6
            if near.any(): n = n / np.linalg.norm(n); q = p[near] - c; u = q @ n; r = np.sqrt(np.maximum((q * q).sum(-1) - u * u, 0)); r2 = r + .06 * s * np.sin(np.arctan2(q[..., 0], q[..., 1]) * 7); e = smax(r2 - s * (1.0 - .45 * np.clip(u / s, 0, 1.2)), np.abs(u - .45 * s) - .55 * s, .006); d[near] = np.minimum(d[near], np.maximum(r - s * .38, np.abs(u - .80 * s) - .06 * s) if hole else np.maximum(e, -np.maximum(r - s * .36, .5 * s - u)))
        return d
    return f
WD = []                                            # weed that hangs from the gallery and the wall
for i, a in enumerate((-2.7, -2.1, -1.5, -.95, .45, 1.0, 1.6, 2.3, 2.9)): r0 = .81; l = (.55, .95, .40, .70, .50, 1.05, .62, .85, .45)[i]; WD.append(([tuple(map(float, world_(V((r0 + .02 * np.sin(k * 3 + i)) * np.sin(a + .06 * np.sin(k * 5 + i)), 3.00 - l * k, (r0 + .02 * np.sin(k * 3)) * np.cos(a + .06 * np.sin(k * 5 + i)))))) for k in np.linspace(0, 1, 7)], a))
def weed(p):
    d = FAR(p)
    for pts, a in WD: d = np.minimum(d, tape(p, pts, [.03, .055, .040, .060, .042, .050, .004], (np.cos(a), 0, -np.sin(a))) - .010)
    return d
def coral(p):
    d = FAR(p)
    for a, s in ((1.18, 1.), (-1.95, .85), (2.75, 1.1)):
        o = world_(unq(a, .20, .10)); n = V(np.sin(a), .0, np.cos(a)); t = V(np.cos(a), 0, -np.sin(a))
        for k, (u, h, w) in enumerate(((0, .52, .15), (-.20, .38, .10), (.20, .42, .12), (-.10, .46, .22), (.11, .34, .26))): e = o + t * (u * s) + V(0, h * s, 0) + n * w; m = o + t * (u * .45 * s) + V(0, h * .45 * s, 0) + n * (w * .8); d = smin(d, chain(p, [tuple(o), tuple(m), tuple(e)], [.060 * s, .045 * s, .032 * s], .02), .02); d = smin(d, cap(p, tuple(m), tuple(m + t * (.10 * s * (-1) ** k) + V(0, .15 * s, 0) + n * .04), .036 * s, .026 * s), .02)
    return d
def buoy(p, part):                                 # a life ring over the railing
    c = world_(V(.775 * np.sin(-.55), 3.10, .775 * np.cos(-.55))); n = V(np.sin(-.55), 0, np.cos(-.55)); q = p - c; w = q @ n - .045; u = q[..., 0] * np.cos(-.55) - q[..., 2] * np.sin(-.55); v = q[..., 1]; d = np.hypot(np.hypot(u, v) - .175, w) - .058
    return d if part == 0 else np.maximum(np.abs(d) - .007, (np.abs(((np.arctan2(v, u) / (np.pi / 2)) % 1) - .5) - .24) * .27)

def aside(v, part):                                # the great claw swings out, so that the beard shows
    return v + V(.36, -.04, -.05) * ss(.66, 1.30, v[:, 2])[:, None] if part in ("skin_d", "skin_e", "tooth", "tooth_b", "toe_b", "toe_c", "barn_c", "barn_d", "thumb") else v

def build_():
    B = [("root", None, (0, 0, 0)), ("body", 0, (0, .70, 0)), ("head", 1, (0, 1.05, .45)), ("tower", 1, tuple(map(float, BASE))), ("beam", 3, tuple(map(float, world_(V(0, 3.42, 0))))), ("claw_l", 1, (.56, .92, .66)), ("thumb", 5, (1.08, 1.18, 1.62)), ("claw_r", 1, (-.56, .92, .66)), ("lantern", 7, (LC[0], 1.08, LC[1])), ("beard", 2, (0, 1.05, 1.02)), ("feel_l", 2, (.12, 1.25, .98)), ("feel_r", 2, (-.12, 1.25, .98)), ("vane", 3, tuple(map(float, world_(V(0, 4.17, 0)))))] + [(f"step_{i}{s}", 1, (HIPS[i][0] * m, *HIPS[i][1:])) for i in range(3) for s, m in (("l", 1), ("r", -1))]
    front = lambda v: (lambda h: {"head": h, "body": 1 - h})(ss(.55, .85, v[:, 2])); T = ((-1.55, .35, -2.05), (1.40, 3.85, .75)); TOP_ = lambda y0, y1, r: (lambda c: (tuple(np.minimum(c[0], c[1]) - V(r, .10, r)), tuple(np.maximum(c[0], c[1]) + V(r, .10, r))))((world_(V(0, y0, 0)), world_(V(0, y1, 0))))
    S = ((-.92, .55, -.40), (.92, 1.58, 1.18)); GL = ((.30, .30, .42), (1.50, 1.70, 2.58)); GS = ((-1.32, .55, .42), (-.30, 1.48, 2.02)); LP = ((-1.12, .40, 1.68), (-.76, 1.10, 2.04)); LG = ((-2.14, -.02, -1.34), (2.14, 1.54, 1.04))
    P = {"skin": (lambda p: shell_(p) - bumps(p), *S, .0190, front), "skin_b": (stalks, (-.45, 1.10, .60), (.45, 1.90, 1.15), .0130, "head"), "skin_c": (legs, *LG, .0200, leg_skin), "skin_d": (great, *GL, .0165, "claw_l"), "skin_e": (thumb, *GL, .0165, "thumb"), "skin_f": (small, *GS, .0140, "claw_r"), "ball": (balls, (-.50, 1.58, .80), (.50, 2.02, 1.24), .0120, "head"),
         "spot": (spots, *S, .0120, front), "belly": (under, *S, .0130, front), "band": (bands, *LG, .0150, leg_skin), "toe": (toes, (-2.14, -.02, -1.34), (2.14, .36, 1.04), .0130, leg_skin), "tooth": (teeth_a, (.62, .72, 1.85), (1.10, .98, 2.48), .0100, "claw_l"), "tooth_b": (teeth_b, (.70, 1.08, 1.88), (1.10, 1.30, 2.42), .0100, "thumb"), "toe_b": (tip_l, (.50, .45, 2.1), (1.2, 1.0, 2.58), .0120, "claw_l"), "toe_c": (tip_b, (.50, 1.0, 2.1), (1.2, 1.65, 2.58), .0120, "thumb"),
         "lamp": (lamp_f, *LP, .0085, "lantern"), "wick": (lamp_g, *LP, .0100, "lantern"), "foam": (beard, (-.62, .16, .75), (.62, 1.18, 1.32), .0120, "beard"), "foam_b": (stache, (-.74, .88, .84), (.74, 1.34, 1.30), .0105, "head"), "foam_c": (brow, (-.60, 1.78, .94), (.60, 2.12, 1.26), .0085, "head"), "feel": (feel, (-1.40, 1.18, .90), (1.40, 1.92, 1.94), .0100, "feel_"),
         "wall": (tower, *T, .0210, "tower"), "stripe": (stripe, *T, .0140, "tower"), "brick": (bricks, *T, .0150, "tower"), "mortar": (mortar, *T, .0200, "tower"), "rock": (rock, (-1.45, .30, -1.95), (1.45, 1.40, .70), .0200, "tower"), "deck": (deck, *TOP_(2.80, 3.15, .95), .0140, "tower"), "rail": (rail, *TOP_(2.98, 3.36, .92), .0095, "tower"),
         "frame": (frame, *TOP_(3.08, 3.76, .52), .0100, "tower"), "glass": (room, *TOP_(3.10, 3.74, .50), .0095, "tower"), "beam": (light, *TOP_(3.08, 3.66, .30), .0130, "beam"), "roof": (roof, *TOP_(3.68, 4.12, .62), .0130, "tower"), "vane": (vane, *TOP_(4.08, 4.62, .30), .0085, "vane"),
         "pane": (pane, *T, .0140, "tower"), "sill": (sill, *T, .0120, "tower"), "door": (door, (-.40, 1.20, -.60), (.70, 2.30, .55), .0110, "tower"), "jamb": (jamb, (-.40, 1.20, -.60), (.70, 2.30, .65), .0110, "tower"), "knob": (knob, (-.40, 1.40, -.40), (.70, 2.10, .55), .0085, "tower"),
         "barn": (barn(BC, 0), (-1.60, .45, -2.10), (1.60, 2.35, .70), .0120, "tower"), "barn_b": (barn(BC, 1), (-1.60, .45, -2.10), (1.60, 2.35, .70), .0110, "tower"), "barn_c": (barn(CB_, 0), (1.0, .85, 1.25), (1.60, 1.60, 1.80), .0095, "claw_l"), "barn_d": (barn(CB_, 1), (1.0, .85, 1.25), (1.60, 1.60, 1.80), .0085, "claw_l"),
         "weed": (weed, *TOP_(1.80, 3.05, .98), .0125, "tower"), "coral": (coral, (-1.65, .70, -2.10), (1.70, 1.80, .55), .0135, "tower"), "ring": (lambda p: buoy(p, 0), *TOP_(2.80, 3.40, 1.05), .0110, "tower"), "ring_b": (lambda p: buoy(p, 1), *TOP_(2.80, 3.40, 1.05), .0090, "tower")}
    look = dict(eye=(.285, 1.800, .112, .124), iris=((196, 92, 20), (255, 226, 110)), ink=(24, 34, 62), lid=((74, 128, 176, 255), .42), tilt=-.022, mouth=(1., "none"), depth=(.95, 1.30))
    return B, P, (balls, (-.462, .462), (1.640, 1.960), look, "head", .005)
if __name__ == "__main__": B, P, F = build_(); make("pharnacle", B, P, F, .34, aside)

"""Sculpts Regaco, the aspect of Mercy (Chesed: generosity, creation without conditions): a toad as large as a hill that carries its young in its own back, each in an egg of light.
It gives without asking and without stopping, and the lake rises with what it gives. When it opens, its throat swells into a night sky and all its young wake and rise round it.
In units of ten metres; the water stands at 0 and it goes on below. Writes godot/showcase/regaco.glb. Usage: python tools/sculpt/regaco.py
"""
from aspect import *

a = Aspect("regaco"); a.bone("root", None, (0, 0, 0)); a.bone("body", "root", (0, 1.0, -.6)); a.bone("head", "body", (0, 1.9, .5)); a.bone("jaw", "head", (0, 1.75, .6)); rng = np.random.default_rng(8)
flow = blend("body", "head", -.1, 1.1)
WART = []
def bulk(p):
    d = smin(ell(p, (0, 1.05, -.95), (2.30, 1.75, 2.45)), ell(p, (0, 1.75, 1.15), (1.80, 1.12, 1.45)), .7); q = sx(p)
    d = smin(d, ell(q, (1.00, 2.72, 1.42), (.56, .54, .58)), .30); d = smin(d, ell(q, (1.35, 1.35, 1.15), (.75, .85, .80)), .5)
    return smin(d, cap(q, (1.12, 2.78, .9), (1.50, 2.20, -1.1), .22, .16), .35)
MY = lambda p: 1.78 + .045 * np.cos(p[..., 0] * 1.35) - .16 * ss(1.0, 1.7, np.abs(p[..., 0]))      # where its lips meet: almost straight, turned down a little at the ends
lip = lambda p: np.abs(p[..., 1] - MY(p)) + 9 * (p[..., 2] < .55)
wob = lambda p: .022 * np.sin(p[..., 0] * 6.1 + 1) * np.sin(p[..., 1] * 5.3) * np.sin(p[..., 2] * 5.7 + 2)
skin = lambda p: bulk(p) + wob(p) + .085 * np.exp(-(lip(p) / .055) ** 2) - .050 * np.exp(-((lip(p) - .13) / .09) ** 2)
BL, BH = (-2.7, -1.0, -3.6), (2.7, 3.5, 2.9)
EGG = []                                             # where the young lie: a spiral over its back
for k in range(30):
    t = k * 2.39996; r = .23 + .345 * np.sqrt(k); x, z = r * np.sin(t) * .95, -1.15 + r * np.cos(t) * 1.02
    if z > .55 or abs(x) > 1.85: continue
    y = next(y for y in np.linspace(3.6, 0, 500) if bulk(V(x, y, z)[None])[0] < 0); e = .01; g = V(*[float(bulk(V(x, y, z)[None] + V(*(np.eye(3)[i] * e)))[0] - bulk(V(x, y, z)[None] - V(*(np.eye(3)[i] * e)))[0]) for i in range(3)]); EGG.append((V(x, y, z), unit(*g), .235 - .0022 * k))
def pits(p): return least(*[L(p - c - n * .03) - r for c, n, r in EGG])
def rims(p): return least(*[np.hypot(np.hypot(L(np.cross(p - c, n)), 0) - r - .015, (p - c) @ n - .02) - .055 for c, n, r in EGG])
a.shape("skin", lambda p: smax(smin(skin(p), rims(p), .05), -pits(p), .02), BL, BH, .036, flow, .5)
low = lambda p: 1.72 - .16 * np.abs(p[..., 0]) ** 1.5 + .10 * np.sin(p[..., 0] * 5) - p[..., 1]
a.shape("belly", lambda p: most(np.abs(skin(p)) - .030, -(low(p) + .0) - .0 if False else p[..., 1] - 1.62 + .10 * p[..., 0] ** 2 - .05 * np.sin(p[..., 0] * 7) * np.sin(p[..., 1] * 6), .35 - p[..., 2]), (-2.4, -1, .2), (2.4, 2.0, 2.9), .034, flow, .35)
a.shape("mouth", lambda p: most(np.abs(skin(p) + .012) - .030, lip(p) - .022), (-2.0, 1.4, .4), (2.0, 2.1, 2.9), .022, flow, .4)
for i, (c, n, r) in enumerate(EGG):
    a.bone(f"egg{i}", "body", c); m = a.faces(f"egg{i}"); orb(m, "egg", c + n * .05, r * .86, 14); u = unit(*np.cross(n, V(.3, .1, 1))); w = np.cross(n, u)
    P = [c + n * (.05 + r * .87) + (u * np.cos(t + i) + w * np.sin(t + i)) * r * k for t, k in ((0, .30), (.8, .34), (1.7, .36), (2.7, .33), (3.6, .22))]; m.tube("tadpole", P, [r * .30, r * .27, r * .15, r * .08, .004], 7)
# warts that glow a little, larger along its brow and back
m = a.faces(flow)
for k in range(190):
    x, z = rng.uniform(-2.2, 2.2), rng.uniform(-3.0, 2.2); y = next((y for y in np.linspace(3.6, .25, 240) if bulk(V(x, y, z)[None])[0] < 0), None)
    if y is None or min(np.linalg.norm(V(x, y, z) - c) - r for c, _, r in EGG) < .16 or (z > .9 and y < 2.1) or np.hypot(abs(x) - 1.02, z - 1.5) < .62: continue
    orb(m, "wart" if k % 3 else "spark", (x, y - .015, z), rng.uniform(.035, .10), 8)

# ---- eyes: heavy lids, a pupil like a star ------------------------------------------------------------------------
EYE = V(1.06, 2.86, 1.60); EN = unit(.42, .16, .90); ER = .46; UP = unit(*(V(0, 1, 0) - EN * EN[1])); SD = np.cross(UP, EN); eb = around([EYE], .56)
for s, m_ in (("l", 1), ("r", -1)): a.bone("eye_" + s, "head", EYE * V(m_, 1, 1)); a.bone("lid_" + s, "head", EYE * V(m_, 1, 1))
def disc_(shape, out): return lambda p: (lambda q: most(np.abs(L(q) - ER) - out, shape(q @ SD, q @ UP), -(q @ EN)))(p - EYE)
a.shape("orb", lambda p: L(p - EYE) - ER, *eb, .030, "eye_", both=True)
a.shape("iris", disc_(lambda x, y: np.hypot(x, y) - .335, .012), *eb, .015, "eye_", both=True)
a.shape("iris_b", disc_(lambda x, y: np.abs(np.hypot(x, y) - .335) - .024, .017), *eb, .012, "eye_", both=True)
a.shape("pupil", disc_(lambda x, y: np.hypot(x, y) - .150 - .085 * np.cos(np.arctan2(x, y) * 5), .020), *eb, .011, "eye_", both=True)
a.shape("glint", disc_(lambda x, y: least(np.hypot(x + .14, y - .13) - .060, np.hypot(x - .13, y + .16) - .034), .027), *eb, .012, "eye_", both=True)
a.shape("lid", lambda p: (lambda q: smax(np.abs(L(q) - ER - .040) - .032, (.055 - .5 * (q @ SD) ** 2 - .10 * (q @ SD) - q @ UP) * .9, .02))(p - EYE), *eb, .020, "lid_", both=True)
a.shape("lid", lambda p: (lambda q: smax(np.abs(L(q) - ER - .034) - .028, (q @ UP + .25 - .6 * (q @ SD) ** 2) * .9, .02))(p - EYE), *eb, .020, "head", both=True)
for s in (-1, 1): a.shape("void", lambda p, s=s: ell(p, (s * .20, 2.30, 2.52), (.05, .035, .08)), (s * .2 - .15, 2.15, 2.3), (s * .2 + .15, 2.45, 2.7), .012, "head")

# ---- arms that hold a light between them, legs folded at its sides ---------------------------------------------------------
ARM = [(1.55, 1.25, 1.05), (2.45, .62, 1.75), (1.95, .42, 2.85), (1.30, .55, 3.35)]
w = a.limbs(["arm0_", "arm1_", "hand_"], "body", ARM)
a.shape("skin", lambda p: rope(p, ARM, [.58, .42, .30, .26], .12, 6) + wob(p), *around(ARM, .75), .032, w, .4, True)
for i, d in enumerate(((-.35, .10, .62), (-.05, .02, .85), (.32, -.02, .85), (.62, -.05, .55))):
    c = V(*ARM[3]); P = [c, c + V(*d) * .55 + V(0, .08, 0), c + V(*d) * 1.15 + V(0, -.02, 0)]; a.shape("skin", lambda p, P=P: rope(p, [at(x) for x in P], [.17, .11, .085], .04, 5), *around(P, .3), .020, "hand_", .4, True)
    m = a.faces("hand_", True)
    for t in np.arange(5) * 2 * np.pi / 5: o = V(np.sin(t), .35 * np.cos(t), np.cos(t)) * .5 + unit(*d) * .5; m.tube("tip", [P[2], P[2] + unit(*o) * .13], [.045, .05], 6); orb(m, "spark", P[2] + unit(*o) * .17, .055, 8)
LEG = [(1.55, .75, -2.05), (2.85, .95, -1.15), (2.65, .20, -2.35), (3.25, .02, -1.05)]
w = a.limbs(["leg0_", "leg1_", "foot_"], "body", LEG); a.shape("skin", lambda p: least(rope(p, LEG[:3], [.85, .70, .34], .15, 6), rope(p, LEG[1:], [.30, .34, .22], .1, 6)) + wob(p), *around(LEG, 1.0), .038, w, .4, True)
for d in ((-.3, 0, 1.0), (.15, 0, 1.1), (.60, 0, .9), (.95, 0, .5)): c = V(*LEG[3]); a.shape("skin", lambda p, d=d, c=c: cap(p, at(c), at(c + V(*d) * .95), .17, .07), *around([c, c + V(*d)], .3), .026, "foot_", .35, True)
a.shape("web", lambda p: most(np.abs(p[..., 1] - .03) - .025, L((p - V(*LEG[3])) * V(1, 1, 1)) - .78, -(p[..., 2] - LEG[3][2]) - .1), *around([LEG[3]], 1.0), .030, "foot_", .3, True)
GIFT = V(0, 1.02, 3.72); a.bone("gift", "body", GIFT); m = a.faces("gift"); orb(m, "egg", GIFT, .42, 18)
P = [GIFT + V(np.cos(t) * .24, np.sin(t) * .24, .36) for t in np.linspace(.4, 4.2, 9)]; m.tube("tadpole", P, np.linspace(.13, .01, 9), 8)
for R, l in ((.62, .3), (.72, -.5)):
    with m.at(*GIFT, lean=1.2 + l, roll=l): m.tube("ray", [(R * np.sin(t), 0, R * np.cos(t)) for t in np.linspace(0, 2 * np.pi, 31)], .016, 4)

# ---- a mane of light, like the willow's: strands that hang from its brow and its sides ---------------------------------------------
for i in range(4): a.bone(f"mane{i}_l", "head", (1.7, 2.5 - .1 * i, .9 - .55 * i)); a.bone(f"mane{i}_r", "head", (-1.7, 2.5 - .1 * i, .9 - .55 * i))
for i in range(4):
    m = a.faces(f"mane{i}_", True)
    for k in range(9):
        z = 1.0 - .55 * i - .06 * k; x = 1.40 + .16 * (k % 3); y = next((y for y in np.linspace(3.5, .2, 240) if bulk(V(x, y, z)[None])[0] < 0), None)
        if y is None: continue
        h = 1.0 + .9 * abs(np.sin(k * 2.1 + i)); out = .55 + .1 * (k % 2); P = smooth([(x, y - .03, z), (x + out * .75, y + .10, z - .02), (x + out * 1.15, y - h * .45, z - .05), (x + out * 1.2, max(.05, y - h), z - .05)], 5)
        m.tube("strand", P, np.linspace(.032, .012, len(P)), 4); [orb(m, "spark" if j % 2 else "leaf", c, .050 - .0012 * j, 6) for j, c in enumerate(P[4:])]
# a crown of small buds between its eyes
m = a.faces("head")
for k, x in enumerate((-.45, -.22, 0, .22, .45)): y = next(y for y in np.linspace(3.6, 0, 500) if bulk(V(x, y, 1.45)[None])[0] < 0); h = .62 - abs(x) * .7; m.tube("strand", [(x, y - .03, 1.45), (x * 1.15, y + h * .6, 1.42), (x * 1.5, y + h, 1.55)], [.045, .03, .02], 5); orb(m, "leaf" if k % 2 else "egg", (x * 1.5, y + h + .05, 1.57), .085, 9)

# ---- open: its throat becomes a sky --------------------------------------------------------------------------------------------------
SC = V(0, .95, 2.05); a.bone("sac", "jaw", SC); m = a.faces("sac"); orb(m, "sky", SC, 1.42, 30)
for k in range(110):
    y = 1 - 2 * (k + .5) / 110; t = k * 2.39996; r = np.sqrt(1 - y * y); d = V(r * np.sin(t), y, r * np.cos(t))
    if d[2] > -.35: orb(m, "star", SC + d * 1.425, .018 + .030 * rng.random() ** 2, 6)
d_ = lambda u, v: SC + unit(u, v, 1.35) * 1.44
LIT = [(0, .95), (.42, .66), (-.42, .66), (.45, .22), (-.45, .22), (0, .02), (.42, -.26), (-.42, -.26), (0, -.48), (0, -.85)]
for u, v in ((1, 2), (1, 3), (2, 3), (2, 4), (3, 5), (4, 5), (1, 6), (4, 6), (5, 6), (4, 7), (5, 8), (6, 7), (6, 8), (6, 9), (7, 8), (7, 9), (8, 9), (9, 10)): p, q = LIT[u - 1], LIT[v - 1]; m.tube("web_l", [d_(p[0] + (q[0] - p[0]) * t, p[1] + (q[1] - p[1]) * t) for t in np.linspace(0, 1, 5)], .014, 4)
for i, c in enumerate(LIT): orb(m, "lamp", d_(*c), .13 if i == 3 else .072, 10)
a.write()

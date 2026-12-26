"""Sculpts Rascunho, the aspect of Wisdom (Chokhmah: the first flash, creation and inspiration): a snail made of ink whose shell is a rolled-up scroll.
Everything that exists was written on it first, and crossed out, and written again. It feels its way with two pens, and what it writes comes true for a while. When it opens, the scroll unrolls into three turning bands, and in their middle is the one point from which every drawing begins.
In units of ten metres, with the ground at 0. The writing is invented and says nothing. Writes godot/showcase/rascunho.glb. Usage: python tools/sculpt/rascunho.py
"""
from aspect import *

a = Aspect("rascunho"); a.bone("root", None, (0, 0, 0)); a.bone("body", "root", (0, .6, -.6)); rng = np.random.default_rng(14)
NK = [(0, .60, 1.10), (0, 1.05, 2.10), (0, 1.80, 2.85), (0, 2.35, 3.40)]; a.limb(["neck0", "neck1", "head"], "body", NK); a.bone("tail0", "body", (0, .5, -2.0)); a.bone("tail1", "tail0", (0, .35, -3.4))
flow = follow(["tail1", "tail0", "body", "neck0", "neck1", "head"], [(0, .25, -5.2), (0, .35, -3.4), (0, .5, -2.0), NK[0], NK[1], NK[2], NK[3]], .4)
def slug(p):
    x, y, z = p[..., 0], p[..., 1], p[..., 2]
    d = smin(ell(p, (0, .55, -.55), (1.15, .85, 2.9)), cap(p, (0, .42, -2.2), (0, .14, -5.0), .62, .07), .5); d = smin(d, rope(p, NK, [.98, .86, .66, .52], .2, 6), .35); d = smin(d, ell(p, (0, 2.42, 3.42), (.70, .60, .66)), .25)
    foot = np.maximum(np.hypot(x / 1.0, 0) - (1.45 + .13 * np.sin(z * 3.1 + 1.5 * np.sign(x)) + .05 * np.sin(z * 7.3)) * np.sqrt(np.clip(1 - ((z + 1.35) / 3.95) ** 2, .0, 1)), np.maximum(np.abs(y - .10 - .05 * np.sin(z * 3.1 + 1)) - .09, np.abs(z + 1.35) - 3.75)); d = smin(d, foot * .7, .30)
    return smax(d, -.02 - y, .04)
wrinkle = lambda p: .030 * np.abs(np.sin(p[..., 2] * 4.3 + 1.6 * np.sin(p[..., 1] * 3 + p[..., 0]) + p[..., 1] * 3.0)) * ss(.25, .7, p[..., 1])
hide = lambda p: slug(p) + wrinkle(p); SB = ((-1.9, -.1, -5.3), (1.9, 3.3, 4.3))
a.shape("ink", hide, *SB, .038, flow, .5)
a.shape("ink_b", lambda p: most(np.abs(hide(p)) - .028, p[..., 1] - .30 - .10 * np.sin(p[..., 2] * 5 + 2 * np.sin(p[..., 0] * 3))), *SB, .036, flow, .35)
a.shape("ink_c", lambda p: most(np.abs(hide(p)) - .024, .13 + .5 * np.sin(p[..., 2] * 1.9 + p[..., 1] * 2.2 + .8 * np.sin(p[..., 1] * 4)) * np.sin(p[..., 1] * 3.1 + 1.0 * p[..., 0]) * -1, .38 - p[..., 1], p[..., 1] - 2.0), *SB, .036, flow, .35)
m = a.faces(flow)                                    # stars in the ink
for k in range(150):
    s = rng.choice((-1, 1)); y, z = rng.uniform(.25, 2.8), rng.uniform(-3.6, 3.9); x = next((x for x in np.linspace(1.9, 0, 160) if hide(V(x * s, y, z)[None])[0] < 0), None)
    if x is None: continue
    orb(m, "star", (x * s, y, z), rng.uniform(.014, .050), 6)
a.shape("mouth", lambda p: paint(hide, lambda q: np.hypot(q[..., 0] / 1.6, q[..., 1] - 2.02 - .10 * np.abs(q[..., 0])) - .055 + 9 * (q[..., 2] < 3.4), .030)(p), (-.4, 1.7, 3.3), (.4, 2.3, 4.3), .015, "head")
for s in (-1, 1): a.shape("ink_b", lambda p, s=s: rope(p, [(s * .10, 2.02, 3.98), (s * .30, 1.92, 4.06), (s * .44, 1.76, 4.10)], [.07, .06, .03], .02, 4), *around([(s * .3, 1.9, 4.05)], .35), .018, "head")

# ---- eyes on long stalks, each in the rings of an astrolabe --------------------------------------------------------------------
ST = [(.34, 2.70, 3.50), (.62, 3.55, 3.72), (.98, 4.35, 3.80), (1.20, 5.05, 4.05)]; w = a.limbs(["stalk0_", "stalk1_", "stalk2_"], "head", ST)
a.shape("ink", lambda p: rope(p, ST, [.23, .165, .125, .15], .05, 6) - .014 * np.sin(p[..., 1] * 22), *around(ST, .35), .022, w, .4, True)
EY = V(1.24, 5.34, 4.14); ER = .40; EN = unit(.12, -.10, 1.); UP = unit(*(V(0, 1, 0) - EN * EN[1])); SD = np.cross(UP, EN); eb = around([EY], .5)
for s, m_ in (("l", 1), ("r", -1)): a.bone("eye_" + s, "stalk2_" + s, EY * V(m_, 1, 1)); a.bone("lid_" + s, "stalk2_" + s, EY * V(m_, 1, 1)); a.bone("rings_" + s, "stalk2_" + s, EY * V(m_, 1, 1))
def disc_(shape, out): return lambda p: (lambda q: most(np.abs(L(q) - ER) - out, shape(q @ SD, q @ UP), -(q @ EN)))(p - EY)
a.shape("orb", lambda p: L(p - EY) - ER, *eb, .028, "eye_", both=True); a.shape("iris", disc_(lambda x, y: np.hypot(x, y) - .265, .012), *eb, .014, "eye_", both=True); a.shape("iris_b", disc_(lambda x, y: np.abs(np.hypot(x, y) - .265) - .018, .016), *eb, .010, "eye_", both=True)
a.shape("pupil", disc_(lambda x, y: least(np.hypot(x, y) - .085, np.maximum(np.abs(x) - .022 * (1 - np.abs(y) / .23), np.abs(y) - .23), np.maximum(np.abs(y) - .022 * (1 - np.abs(x) / .23), np.abs(x) - .23)), .019), *eb, .008, "eye_", both=True)
a.shape("glint", disc_(lambda x, y: np.hypot(x + .13, y - .13) - .045, .024), *eb, .010, "eye_", both=True)
a.shape("ink", lambda p: (lambda q: smax(np.abs(L(q) - ER - .034) - .028, (.17 - .6 * (q @ SD) ** 2 + .25 * (q @ SD) - q @ UP) * .9, .015))(p - EY), *eb, .017, "lid_", both=True)
m = a.faces("rings_", True)
for R, t0, r0 in ((.60, 1.57, 0.), (.68, 1.0, .5)):
    with m.at(*EY, lean=t0, roll=r0): m.tube("gold", [(R * np.sin(t), 0, R * np.cos(t)) for t in np.linspace(0, 2 * np.pi, 37)], .026, 5); [m.tube("gold", [(R * np.sin(t), 0, R * np.cos(t)), ((R + .09) * np.sin(t), 0, (R + .09) * np.cos(t))], .012, 4) for t in np.arange(12) * np.pi / 6]
orb(m, "red", EY + V(0, .70, 0), .055, 8)

# ---- two pens it feels its way with ----------------------------------------------------------------------------------------------------
PN = [(.36, 2.12, 3.86), (.62, 2.02, 4.42), (.86, 1.45, 4.86), (1.00, .82, 5.06)]; w = a.limbs(["pen0_", "pen1_", "pen2_"], "head", PN)
a.shape("ink", lambda p: rope(p, PN[:3], [.14, .10, .10], .04, 6), *around(PN[:3], .25), .018, w, .4, True); m = a.faces("pen2_", True); A_, B_ = V(*PN[2]), V(*PN[3]); d = unit(*(B_ - A_)); n = unit(*np.cross(d, V(1, 0, 0))); sd = np.cross(d, n)
m.tube("gold", [A_ - d * .12, A_ + d * .10], .135, 10); m.tube("wood", [A_ + d * .08, A_ + d * .34], [.115, .095], 10); m.tube("gold", [A_ + d * .32, A_ + d * .40], .11, 10)
for f in (1, -1):
    N0 = A_ + d * .38; q = [N0 + n * .07 * f, N0 + sd * .16 + d * .22, N0 + d * .85, N0 - sd * .16 + d * .22]; m.face("steel", q[0], q[1], q[2], out=n * f + sd); m.face("steel", q[0], q[2], q[3], out=n * f - sd); m.tube("pupil", [N0 + d * .30 + n * .05 * f, N0 + d * .80 + n * .01 * f], .010, 4); orb(m, "pupil", N0 + d * .30 + n * .045 * f, .035, 7)
orb(m, "drop", A_ + d * 1.27, .06, 8); m.tube("drop", [A_ + d * 1.22, A_ + d * 1.22 + V(0, -.34, 0)], [.018, .010], 5); orb(m, "drop", A_ + d * 1.22 + V(0, -.36, 0), .045, 7)
# a plume at the root of each stalk, like a quill behind an ear
m = a.faces("head", True); C_ = [V(*c) for c in smooth([(.52, 2.62, 3.10), (.95, 3.10, 2.65), (1.35, 3.95, 2.15), (1.50, 4.75, 1.45)], 7)]; m.tube("gold", C_, np.linspace(.032, .008, len(C_)), 5)
for s in (-1, 1):
    for i in range(3, len(C_) - 1): p, q = C_[i], C_[i + 1]; t = unit(*(q - p)); o = unit(*np.cross(t, V(1, .1, .2))) * s; wd = lambda k: .34 * np.sin(np.clip((k - 2) / (len(C_) - 3), 0, 1) * np.pi) ** .6; m.face(("teal", "teal_b")[i % 2], p, q, q + o * wd(i + 1) + t * .10, p + o * wd(i) + t * .10); m.face(("teal", "teal_b")[i % 2], p + o * wd(i) + t * .10, q + o * wd(i + 1) + t * .10, q, p)

# ---- the shell: a scroll in three turns and a loose end ------------------------------------------------------------------------------------
SC, W = V(0, 2.95, -1.15), 1.30; a.bone("shell", "body", SC)
R_ = lambda t: .42 + 2.02 * (t / (2 * np.pi * 3)) ** 1.05                                             # t runs from the middle outwards, three turns
def on(t, x, out=0.): r = R_(t) + out; return SC + V(x, r * np.cos(t), -r * np.sin(t))
def glyph(put, k, s):                                # a sign of an invented script: put(part, x0, x1, y0, y1)
    g = np.random.default_rng(k); t = .10 * s; kind = g.integers(0, 6)
    if kind in (0, 3): [put(-.32 * s + (0 if v else 0), .32 * s, v * .32 * s - t / 2, v * .32 * s + t / 2) for v in ((-1, 1) if kind else (0,))]
    if kind in (0, 1, 4): put(-t / 2, t / 2, -.40 * s, .40 * s)
    if kind in (1, 2): put(-.34 * s, .10 * s, .30 * s, .30 * s + t); put(-.34 * s, -.34 * s + t, -.38 * s, .30 * s)
    if kind in (2, 5): put(.20 * s, .20 * s + t, -.38 * s, .20 * s); put(-.20 * s, .20 * s, -.38 * s, -.38 * s + t)
    if kind in (4, 5): put(-.30 * s, -.30 * s + t * 1.6, -.05 * s, -.05 * s + t * 1.6)
    if kind == 3: put(.10 * s, .10 * s + t * 1.6, -.08 * s, -.08 * s + t * 1.6)
def write(m, f, t0, t1, seed, part="text", step=.19):    # f(t, x, out): a sheet; lines of writing across it
    t = t0; row = 0
    while t < t1:
        r = np.linalg.norm(f(t + .01, 0) - f(t, 0)) / .01; dt = step / r; row += 1
        if row % 9 == 0: m.face("gold", f(t, -W * .84, .014), f(t, W * .84, .014), f(t + dt * .22, W * .84, .014), f(t + dt * .22, -W * .84, .014), out=f(t, 0, 1.) - f(t, 0, 0)); t += dt * .8; continue
        for j in range(11):
            x = (j - 5) * W * .152
            if (seed * 7 + row * 5 + j * 3) % 8 == 0: continue
            glyph(lambda x0, x1, y0, y1: m.face(part, f(t - y0 / r, x + x0, .012), f(t - y0 / r, x + x1, .012), f(t - y1 / r, x + x1, .012), f(t - y1 / r, x + x0, .012), out=f(t, 0, 1.) - f(t, 0, 0)), seed * 1000 + row * 20 + j, step * .92)
        t += dt * 1.05
def sheet_(m, f, T, th=.060):
    for t0, t1 in zip(T, T[1:]):
        o = f((t0 + t1) / 2, 0, 1.) - f((t0 + t1) / 2, 0, 0)
        for x0, x1, part in ((-W, -W * .90, "border"), (-W * .90, W * .90, "paper"), (W * .90, W, "border")): m.face(part, f(t0, x0), f(t0, x1), f(t1, x1), f(t1, x0), out=o); m.face("paper_b", f(t0, x0, -th), f(t0, x1, -th), f(t1, x1, -th), f(t1, x0, -th), out=-o)
        for s in (-1, 1): m.face("edge", f(t0, s * W), f(t1, s * W), f(t1, s * W, -th), f(t0, s * W, -th), out=(s, 0, 0))
for k in range(3):
    a.bone(f"wrap{k}", "shell", SC); m = a.faces(f"wrap{k}"); T = np.linspace(2 * np.pi * k, 2 * np.pi * (k + 1), 21 + 9 * k); sheet_(m, on, T)
    if k: write(m, on, T[0] + .05, T[-1] - .1, k)
m = a.faces("shell")
m.tube("wood", [SC - V(W + .28, 0, 0), SC + V(W + .28, 0, 0)], .24, 14)
for s in (-1, 1):
    with m.at(*(SC + V(s * (W + .02), 0, 0)), roll=-s * np.pi / 2): m.turned("gold", [(.40, 0), (.44, .06), (.40, .14), (.26, .20), (.22, .32), (.34, .42), (.38, .54), (.28, .68), (.12, .78), (.16, .86), (.10, .98), (0, 1.04)], 18)
# the loose end, that trails behind it
END = [on(6 * np.pi, 0), SC + V(0, 2.52, -1.15), SC + V(0, 1.75, -2.45), SC + V(0, .15, -3.00), SC + V(0, -1.35, -3.65), SC + V(0, -2.05, -4.75), SC + V(0, -1.70, -5.55)]
names = [f"end{k}" for k in range(5)]; w = a.limb(names, "wrap2", [at(c) for c in END[:5]] + [at(END[6])]); LN = [V(*c) for c in smooth([at(c) for c in END], 6)]
def loose(t, x, out=0.): i = int(np.clip(t, 0, len(LN) - 1.001)); f = t - i; p = LN[i] * (1 - f) + LN[i + 1] * f; g = lambda j: unit(*(LN[min(j + 1, len(LN) - 1)] - LN[max(j - 1, 0)])); d = unit(*(g(i) * (1 - f) + g(i + 1) * f)); n = np.cross(d, V(-1, 0, 0)) * -1; return p + V(x, 0, 0) + n * out
if (loose(3, 0, 1) - loose(3, 0, 0))[1] < 0: _l = loose; loose = lambda t, x, out=0.: _l(t, x, -out)
m = a.faces(w); sheet_(m, loose, np.linspace(0, len(LN) - 1.01, 40)); write(m, loose, .5, len(LN) - 4.5, 9)
e0 = LN[-1]; m = a.faces("end4"); m.tube("wood", [e0 - V(W + .16, 0, 0), e0 + V(W + .16, 0, 0)], .13, 10); [orb(m, "gold", e0 + V(s * (W + .22), 0, 0), .19, 10) for s in (-1, 1)]
# a ribbon that marks the place, and a seal
m = a.faces("wrap2"); t0 = 6 * np.pi - 1.35
for x0, x1, T in ((-.17, .17, np.linspace(t0 - 1.15, t0 + 1.0, 13)),):
    for p, q in zip(T, T[1:]): m.face("red", on(p, x0, .035), on(p, x1, .035), on(q, x1, .035), on(q, x0, .035), out=on(p, 0, 1) - on(p, 0))
c = on(t0 - .55, 0, .05); n = unit(*(on(t0 - .55, 0, 1.) - on(t0 - .55, 0))); m.tube("red", [c, c + n * .10], [.40, .36], 16); m.tube("gold", [c + n * .09, c + n * .13], .24, 6); m.tube("red", [c + n * .10, c + n * .15], .14, 12)
# ink that runs off it
def drips(pts): return lambda p: least(*[rope(p, [(x, y + .05, z), (x, y - l * .4, z), (x, y - l, z)], [r * 1.8, r * .7, r * 1.2], .03, 4) for x, y, z, l, r in pts])
D = [(s * x, y, z, l, .040) for s in (-1, 1) for x, y, z, l in ((.42, 1.72, 3.25, .55), (.55, 1.45, 2.95, .85), (.72, 1.0, 2.35, .6))]; a.shape("drop", drips(D), (-1, .2, 2.1), (1, 1.95, 3.5), .020, flow, .3)

# ---- open: the point, its rays, words in the air, the ten lights -----------------------------------------------------------------------------
a.bone("point", "shell", SC); m = a.faces("point"); orb(m, "core", SC, .34, 14)
for i in range(14): y = 1 - 2 * (i + .5) / 14; t = i * 2.39996; r = np.sqrt(1 - y * y); d = V(r * np.sin(t), y, r * np.cos(t)); crystal(m, ("core", "core_b"), [SC + d * .30, SC + d * (1.5 if i % 2 else .95)], [.075, 0], 4)
a.bone("words", "shell", SC); m = a.faces("words")
for i in range(90):
    y = 1 - 2 * (i + .5) / 90; t = i * 2.39996; r = np.sqrt(1 - y * y); d = V(r * np.sin(t), y * .85, r * np.cos(t)); c = SC + d * (3.5 + .9 * ((i * 7) % 5) / 5); u = unit(*np.cross(V(0, 1, .01), d)); v = np.cross(d, u); s = .30 + .22 * ((i * 3) % 4) / 4
    for f in (1, -1): glyph(lambda x0, x1, y0, y1: m.face("word", c + u * x0 + v * y0, c + u * x1 + v * y0, c + u * x1 + v * y1, c + u * x0 + v * y1, out=d * f), 5000 + i, s)
a.bone("halo", "body", SC + V(0, 1.2, -1.6)); halo(a.faces("halo"), SC + V(0, 1.2, -1.6), 3.4, 2)
a.write()

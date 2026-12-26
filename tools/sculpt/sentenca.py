"""Sculpts Sentenca, the aspect of Severity (Gevurah: judgement, restriction, destruction): a stag beetle armoured in slabs of concrete, whose jaws are two halves of a guillotine.
It has no eyes, only a slit of fire under its hood, like the giants that make up the city. Chains nailed to its legs once held it in the pit; it dragged them out of the walls. When it opens, its back parts, wings of blades unfold out of the furnace inside, and nothing is held back any more.
In units of seven metres, with the ground at 0. Writes godot/showcase/sentenca.glb. Usage: python tools/sculpt/sentenca.py
"""
from aspect import *

a = Aspect("sentenca"); a.bone("root", None, (0, 0, 0)); a.bone("body", "root", (0, 1.75, 0)); rng = np.random.default_rng(6)
x_, y_, z_ = (lambda p: p[..., 0]), (lambda p: p[..., 1]), (lambda p: p[..., 2])
# ---- the back: two wing-cases of slabs with cracks and spikes ----------------------------------------------------------------
dome = lambda p, g=0.: ell(p, (0, 1.72, -1.55), (1.72 + g, 1.42 + g, 2.45 + g))
HINGE = V(.42, 2.55, .35); a.bone("case_l", "body", HINGE); a.bone("case_r", "body", flip(HINGE))
rib = lambda p: .055 * ss(.35, .75, np.abs(((np.arctan2(p[..., 0], p[..., 1] - 1.1) / .30) % 1) - .5) * 2)
slab_ = lambda p: .05 * (np.abs(every_(p[..., 2] + .25 * np.abs(p[..., 0]) + .14 * (np.floor(np.arctan2(p[..., 0], p[..., 1] - 1.1) / .30) % 2), .74)) < .022)
case = lambda p: smax(np.maximum(dome(p) - rib(p) + slab_(p), -(dome(p) + .17)), most(.022 - p[..., 0], 1.42 - .18 * p[..., 0] - p[..., 1], p[..., 2] - .55 + .25 * p[..., 0]), .03) - rough(p, .006, .4)
a.shape("slab", case, (0, 1.0, -4.2), (1.95, 3.4, .75), .028, "case_", .35, True)
a.shape("under", lambda p: most(np.abs(dome(p) + .20) - .02, .05 - p[..., 0], 1.45 - .18 * p[..., 0] - p[..., 1], p[..., 2] - .45), (0, 1.0, -4.2), (1.95, 3.4, .75), .036, "case_", .2, True)
def top(x, z): return next((V(x, y, z) for y in np.linspace(3.6, .9, 300) if dome(V(x, y, z)[None])[0] - rib(V(x, y, z)[None])[0] < 0), V(x, 1.5, z))
m = a.faces("case_", True); IRON = ("iron", "iron_b")
for i, z in enumerate(np.linspace(.05, -3.55, 9)):       # a crest of bent iron spikes on each side of the seam
    h = .55 + .75 * np.sin((i + 1) / 10 * np.pi); c = top(.22, z); crystal(m, IRON, [c - V(0, .12, 0), c + V(.10, h * .5, -.05), c + V(.20, h, -.42 * h)], [.13, .10, 0], 4, .4)
for i in range(11):
    x, z = (.85, 1.25)[i % 2], -.15 - .31 * i; c = top(x, z); n = unit(*(c - V(0, 1.2, z))); h = .30 + .22 * np.sin(i * 2.3) ** 2; crystal(m, IRON, [c - n * .08, c + n * h * .6 + V(0, 0, -.04), c + n * h + V(0, .05, -.22)], [.085, .06, 0], 4, .4)
for i in range(26):                                     # slits of fire between the slabs
    k = i % 5; an = .30 * (k + .5) + .02; z = .10 - .37 * (i // 5) * 1. - .19 * (k % 2) - .35; x = 0; d = V(np.sin(an), np.cos(an), 0); c = V(0, 1.1, z)
    r = next((r for r in np.linspace(2.6, .2, 300) if dome((c + d * r)[None])[0] < 0), 0)
    if r < .9: continue
    q = c + d * r; sd = V(np.cos(an), -np.sin(an), 0); s0 = V(0, 0, 1.)
    if q[1] > 1.65: m.face("fire", q + d * .012 - sd * .035 - s0 * .13, q + d * .012 + sd * .035 - s0 * .13, q + d * .012 + sd * .035 + s0 * .13, q + d * .012 - sd * .035 + s0 * .13, out=d)
# the body under it: iron rings, with the furnace between them
belly = lambda p: ell(p, (0, 1.42, -1.45), (1.48, .98, 2.25))
a.shape("shell", lambda p: smax(belly(p) - .07 * ss(.2, .6, np.abs(every_(p[..., 2], .52)) / .26), p[..., 1] - 1.62, .06), (-1.7, .3, -3.9), (1.7, 1.9, .9), .036, "body", .3)
a.shape("furnace", lambda p: smax(dome(p, -.42), 1.35 - p[..., 1], .05) - .05 * np.sin(p[..., 2] * 9) * np.sin(p[..., 0] * 7), (-1.6, 1.2, -3.9), (1.6, 3.1, .7), .045, "body", .3)
for k in range(6): a.shape("iron", lambda p, k=k: most(np.abs(dome(p, -.34)) - .05, np.abs(p[..., 2] + .15 + .55 * k) - .07, 1.35 - p[..., 1]), (-1.7, 1.2, -3.9), (1.7, 3.2, .7), .036, "body", .25)

# ---- the shield of its neck, a hood, and the head in it ------------------------------------------------------------------------------
a.bone("head", "body", (0, 1.70, 1.35))
shield = lambda p: smin(ell(p, (0, 1.78, .95), (1.55, 1.10, .88)), ell(sx(p), (1.15, 1.62, 1.0), (.55, .60, .60)), .25)
a.shape("slab", lambda p: smax(shield(p) - .045 * (np.abs(every_(np.arctan2(p[..., 0], p[..., 1] - .9), .52)) > .235) * -1 - rough(p, .006, .4), .55 - p[..., 1], .05), (-1.9, .4, -.1), (1.9, 3.1, 2.1), .030, "body", .35)
hood = lambda p: smin(ell(p, (0, 1.95, 1.75), (.98, .95, .95)), cap(p, (0, 2.72, 1.55), (0, 3.05, 2.35), .34, .08), .30)
MO = lambda p: ell(p, (0, 1.78, 2.55), (.66, .72, .82))
a.shape("slab", lambda p: smax(smax(hood(p) - rough(p, .006, .4), -MO(p), .05), .95 - p[..., 1], .05), (-1.2, .8, .6), (1.2, 3.3, 3.0), .024, "head", .4)
a.shape("void", lambda p: np.maximum(np.abs(MO(p) + .075) - .02, hood(p) + .03), (-1.2, .8, .6), (1.2, 3.3, 3.0), .030, "head")
a.shape("rim", lambda p: most(np.abs(hood(p) - .01) - .035, np.abs(MO(p)) - .045, 1.25 - p[..., 1]), (-1.2, .8, .6), (1.2, 3.3, 3.2), .020, "head", .35)
m = a.faces("head"); SL = [V(x, 1.92 + .10 * abs(x) ** 1.5 * 2, 2.22 - .28 * x * x) for x in np.linspace(-.47, .47, 13)]
for p, q in zip(SL, SL[1:]): w0, w1 = (.075 * (1 - (abs(c[0]) / .50) ** 3) for c in (p, q)); m.face("slit", p - V(0, w0, 0), q - V(0, w1, 0), q + V(0, w1, 0), p + V(0, w0, 0), out=(0, 0, 1))
crystal(m, IRON, [(0, 3.0, 2.2), (0, 3.45, 2.75), (0, 4.15, 2.72)], [.20, .15, 0], 4, .78)
for s in (-1, 1):
    crystal(m, IRON, [(s * .62, 2.62, 1.55), (s * 1.02, 3.05, 1.60), (s * 1.18, 3.65, 1.95)], [.17, .13, 0], 4, .78)
    m.tube("iron", smooth([(s * .55, 1.35, 2.35), (s * 1.10, 1.10, 2.90), (s * 1.75, 1.20, 3.05), (s * 2.35, 1.65, 2.85)], 5), np.linspace(.055, .018, 16), 5); [orb(m, "iron_b", c, .075, 6) for c in ((s * 1.10, 1.10, 2.90), (s * 1.75, 1.20, 3.05))]
    for k in range(3): c = V(s * (.14 + .17 * k), 1.12 + .03 * k, 2.42 - .06 * k); crystal(m, IRON, [c, c + V(0, -.30 + .05 * k, .10)], [.055, 0], 4)
# the jaws: beams of concrete with a slanted blade between them
JP = V(.58, 1.45, 2.25); a.bone("jaw_l", "head", JP); a.bone("jaw_r", "head", flip(JP))
JAW = [V(*c) for c in ((.58, 1.45, 2.15), (1.30, 1.50, 2.85), (1.72, 1.62, 3.85), (1.52, 1.80, 4.90), (.78, 1.95, 5.65))]
a.shape("slab", lambda p: rope(p, JAW, [.36, .36, .30, .23, .07], .05, 6) - rough(p, .006, .4), *around(JAW, .5), .026, "jaw_", .4, True)
m = a.faces("jaw_", True); JC = [V(*c) for c in smooth([at(c) for c in JAW], 6)]; IN = lambda i: unit(*(np.cross(V(0, 1, 0), unit(*(JC[min(i + 1, len(JC) - 1)] - JC[max(i - 1, 0)]))))) * -1
for i in range(5, len(JC) - 2):                          # the edge: a row of plates that together are one blade, hot at the lip
    p, q = JC[i], JC[i + 1]; np_, nq = IN(i), IN(i + 1); np_ = np_ if np_[0] < 0 else -np_; nq = nq if nq[0] < 0 else -nq; w = lambda k: .34 + .32 * np.sin(np.clip((k - 5) / (len(JC) - 7), 0, 1) * np.pi); jag = lambda k: .10 * (k % 2)
    e0, e1 = p + np_ * (w(i) + jag(i) + .22), q + nq * (w(i + 1) + jag(i + 1) + .22); b0, b1 = p + np_ * .16, q + nq * .16; m0, m1 = b0 + (e0 - b0) * .80, b1 + (e1 - b1) * .80
    for f in (1, -1): h = V(0, .07 * f, 0); m.face("steel", b0 + h, b1 + h, m1 + h * .8, m0 + h * .8, out=(0, f, 0)); m.face("edge", m0 + h * .8, m1 + h * .8, e1, e0, out=(0, f, 0))
for i in (6, 10, 14, 18): c = JC[i]; o = -IN(i); o = o if o[0] > 0 else -o; crystal(m, IRON, [c + o * .18, c + o * .42 + V(0, .05, .05), c + o * .72 + V(0, .15, .18)], [.13, .09, 0], 4, .4)
for i in (4, 11, 17): t = unit(*(JC[i + 1] - JC[i - 1])); m.tube("iron", [JC[i] - t * .09, JC[i] + t * .09], .42 - .012 * i, 8)

# ---- six legs of beams, nailed chains ---------------------------------------------------------------------------------------------------
LG = [[(1.10, 1.20, 1.15), (2.05, 1.95, 1.75), (3.05, .85, 2.75), (3.45, .06, 3.35)], [(1.20, 1.15, -.35), (2.45, 2.15, -.45), (3.55, .85, -.55), (4.00, .05, -.55)], [(1.10, 1.15, -1.95), (2.15, 2.20, -2.65), (3.00, .95, -3.85), (3.40, .05, -4.55)]]
for i, P in enumerate(LG):
    w = a.limbs([f"leg{i}{j}_" for j in range(3)], "body", P); a0, b0, c0, d0 = (V(*c) for c in P)
    a.shape("slab", lambda p, a0=a0, b0=b0, c0=c0: least(cap(p, at(a0), at(b0), .25, .24), cap(p, at(b0), at(c0), .22, .13)) - rough(p, .006, .4), *around(P[:3], .42), .028, w, .35, True)
    m = a.faces(w, True); mk = lambda u, v, t: u + (v - u) * t
    for u, v, t, r in ((a0, b0, .92, .31), (b0, c0, .06, .29), (b0, c0, .90, .19), (a0, b0, .25, .30)): c = mk(u, v, t); d = unit(*(v - u)); m.tube("iron", [c - d * .07, c + d * .07], r, 8)
    crystal(m, IRON, [c0 + V(0, .05, 0), mk(c0, d0, .5) + V(.10, .06, 0), d0], [.15, .12, .0], 4, .4)
    for k in range(4): c = mk(b0, c0, .22 + .19 * k); n = unit(*(V(0, 1, 0) + V(*P[2]) * V(1, 0, 1) * .15)); crystal(m, IRON, [c + n * .12, c + n * .55 + V(.12, 0, 0)], [.08, 0], 4)
    for s in (-1, 1): crystal(m, IRON, [c0 + (d0 - c0) * .7, d0 + V(.22, .02, s * .32)], [.07, 0], 4)
def links(m, pts, r=.12, w=.040):
    P = [V(*c) for c in smooth(pts, 30)]; out = [P[0]]
    for c in P: out += [c] if np.linalg.norm(c - out[-1]) > r * 1.75 else []
    for i, (u, v) in enumerate(zip(out, out[1:])):
        d = unit(*(v - u)); o = unit(*np.cross(d, V(0, 1, .13))); o = o if i % 2 else np.cross(d, o); c = (u + v) / 2; m.tube("chain", [c + d * r * 1.35 * np.cos(t) + o * r * .75 * np.sin(t) for t in np.linspace(0, 2 * np.pi, 9)], w, 4)
for i, (q0, tail) in enumerate(((V(2.9, 1.0, 2.55), [(3.1, .2, 2.0), (4.3, .08, 2.3), (5.3, .08, 1.5)]), (V(3.35, 1.05, -.52), [(3.6, .2, -1.1), (4.6, .08, -1.6), (5.6, .08, -1.0)]), (V(2.85, 1.15, -3.65), [(3.4, .2, -3.4), (4.3, .08, -4.4), (5.5, .08, -4.2)]))):
    a.limbs([f"chain{i}_"], f"leg{i}1_", [at(q0), at(q0 + V(0, -.5, 0))], True); m = a.faces(f"chain{i}_", True); links(m, [at(q0)] + tail)
    with m.at(*tail[-1], turn=i): m.box("slab", -.30, .30, -.08, .34, -.22, .30); m.box("iron", -.12, .12, .34, .46, -.12, .12)

# ---- open: four wings of blades, a pair of scales as its halo ----------------------------------------------------------------------------
for w, (y0, tilt_a, l) in enumerate(((2.30, .55, 4.6), (2.10, .12, 3.6))):
    r = V(.48, y0, -.25 - .5 * w); a.bone(f"wing{w}_l", "body", r); a.bone(f"wing{w}_r", "body", flip(r)); m = a.faces(f"wing{w}_", True); N = 9
    for i in range(N):
        t = tilt_a + .05 - i * .135; d = unit(np.cos(t), np.sin(t) + .10, -.10 - .16 * i); s = unit(*np.cross(d, V(0, .3, 1))); L_ = l * (1 - .065 * i); wd = .24; c = r + d * .35
        for f in (1, -1): h = V(0, 0, .015 * f); m.face("blade", c + h, c + d * L_ * .55 + s * wd + h, c + d * L_ + h, c + d * L_ * .5 - s * wd * .4 + h, out=(0, 0, f)); m.face("ember", c + h * 1.6, c + d * L_ * .5 + s * wd * .35 + h * 1.6, c + d * L_ * .86 + h * 1.6, c + d * L_ * .46 - s * wd * .12 + h * 1.6, out=(0, 0, f))
a.bone("halo", "body", (0, 4.6, -1.2)); halo(a.faces("halo"), (0, 4.9, -1.2), 2.3, 5)
a.bone("beam", "body", (0, 6.9, -1.2)); m = a.faces("beam"); BC = V(0, 6.9, -1.2)
m.tube("scale", [BC - V(3.2, 0, 0), BC + V(0, .28, 0), BC + V(3.2, 0, 0)], .06, 5); orb(m, "scale", BC + V(0, .28, 0), .24, 10)
for s, n in ((1, "l"), (-1, "r")):
    c = BC + V(3.2 * s, 0, 0); a.bone("pan_" + n, "beam", c); m = a.faces("pan_" + n)
    for t in np.arange(3) * 2 * np.pi / 3: m.tube("scale", [c, c + V(.75 * np.sin(t), -1.9, .75 * np.cos(t))], .022, 4)
    with m.at(*(c - V(0, 2.12, 0))): m.turned("scale", [(.02, -.10), (.55, 0.), (.80, .22), (.76, .24), (.5, .08), (0, .02)], 18)
a.write()

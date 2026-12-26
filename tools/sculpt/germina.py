"""Sculpts Germina, what the seeds have already begun to become: a thing that has never been before, new-born and ninety metres high, which does not want to be made into anybody's plan.
It still wears the shell of the seed as a hood, stands on legs that it has just found out about, and is afraid. When it opens, the shell springs apart, the hood of petals unfolds and it is no longer small.
In units of ten metres, with the ground at 0. Writes godot/showcase/germina.glb. Usage: python tools/sculpt/germina.py
"""
from aspect import *

a = Aspect("germina"); a.bone("root", None, (0, 0, 0)); a.bone("body", "root", (0, 4.3, -.5)); rng = np.random.default_rng(4)
# ---- a small body on long legs ----------------------------------------------------------------------------------------
body = lambda p: smin(ell(p, (0, 4.45, -.65), (.92, .86, 1.35)), cap(p, (0, 4.75, .25), (0, 5.7, .85), .55, .40), .5)
a.shape("skin", body, (-1.3, 3.2, -2.4), (1.3, 6.4, 1.6), .036, "body", .4)
w0 = .030                                            # lines of growth along it
a.shape("vein", paint(body, lambda p: np.abs(every_(np.arctan2(p[..., 0], p[..., 1] - 4.3) + .25 * np.sin(p[..., 2] * 2.2), np.pi / 7)) * .8 - w0 * ss(1.0, -.6, p[..., 2]), .022), (-1.3, 3.2, -2.4), (1.3, 6.4, 1.6), .024, "body", .35)
LEG = {"f": [(.55, 4.6, .15), (.95, 3.1, .75), (.80, 1.55, .15), (1.25, .10, .95)], "b": [(.60, 4.5, -1.35), (1.15, 3.2, -.95), (1.00, 1.65, -2.05), (1.45, .10, -1.75)]}
for k, P in LEG.items():
    w = a.limbs([f"{k}0_", f"{k}1_", f"{k}2_"], "body", P)
    a.shape("skin", lambda p, P=P: least(smin(rope(p, P, [.40, .20, .165, .15], .06, 9), least(L(p - V(*P[1])) - .27, L(p - V(*P[2])) - .235), .10)), *around(P, .55), .030, w, .4, True)
    f = V(*P[3]); toes = [[at(f + V(0, .12, 0)), at(f + V(np.sin(t) * .42, .15, np.cos(t) * .42)), at(f + V(np.sin(t) * .85, .03, np.cos(t) * .85)), at(f + V(np.sin(t + .3) * 1.15, .16, np.cos(t + .3) * 1.15))] for t in (-1.1, -.2, .7, 2.4)]
    a.shape("vein", lambda p, T=toes: least(*[rope(p, q, [.15, .10, .065, .02], .03, 6) for q in T]), *around([c for q in toes for c in q], .2), .024, f"{k}2_", .4, True)       # its toes are rootlets
# ---- a tail like a young fern ------------------------------------------------------------------------------------------------
TP = [(0, 4.7, -1.8), (0, 5.6, -2.9), (0, 7.0, -3.3)]; cs = V(0, 7.45, -2.55); cur = [cs + V(0, np.sin(t), np.cos(t)) * .80 * (1 - .115 * i) for i, t in enumerate(np.linspace(np.pi * 1.10, -np.pi * 1.6, 9))]; P = [V(*c) for c in TP[:2]] + cur; w = a.limb(["tail0", "tail1"], "body", [P[0], P[2], P[5]])
a.shape("skin", lambda p: rope(p, [at(c) for c in P], list(np.linspace(.33, .075, len(P))), .03, 5), *around(P, .45), .028, w, .4); m = a.faces(w)
for i, c in enumerate(np.linspace(0, 1, 26)):
    u = c * (len(P) - 1.01); j = int(u); q = P[j] + (P[j + 1] - P[j]) * (u - j); d = unit(*(P[j + 1] - P[j])); n = np.cross(d, V(1, 0, 0)); l = .62 * (1 - .75 * c)
    for s in (-1, 1): e = q + (V(s, 0, 0) * .85 + n * -.4) * l; m.face("leaf", q + d * .08, q + (e - q) * .5 + d * .13 * (1.2 - c), e, q + (e - q) * .5 - d * .13 * (1.2 - c), q - d * .08, out=n); m.face("leaf", q - d * .08, q + (e - q) * .5 - d * .13 * (1.2 - c), e, q + (e - q) * .5 + d * .13 * (1.2 - c), q + d * .08, out=-n)
# ---- the head: a soft round face in the seed's shell --------------------------------------------------------------------------
a.bone("neck", "body", (0, 5.4, .65)); a.bone("head", "neck", (0, 6.1, 1.0)); HC = V(0, 6.75, 1.25)
skull = lambda p: smin(ell(p, HC, (1.12, .98, 1.0)), ell(p, HC + V(0, -.36, .48), (.72, .46, .58)), .25)
HB = (HC - V(1.7, 1.6, 1.8), HC + V(1.7, 2.2, 1.6))
a.shape("skin", skull, *HB, .030, "head", .4)
if True:
    E0 = HC + V(.50, .02, .78); eye = lambda p, g=0.: ell(p, at(E0), (.33 + g, .43 + g, .30 + g))
    a.shape("rim", lambda p: eye(p, .045), E0 - .6, E0 + .6, .020, "head", .4, True); a.shape("eye", lambda p: eye(p + V(-.02, 0, -.05)), E0 - .6, E0 + .6, .018, "head", .4, True)
    m = a.faces("head", True)
    f_ = lambda x, y: next((z for z in np.linspace(1.6, 0, 400) if eye(V(E0[0] + x, E0[1] + y, E0[2] + z)[None] + V(-.02, 0, -.05))[0] < 0), .2)
    for part, cx, cy, rx, ry, o in (("spark", .0, -.15, .17, .15, .03), ("spark_b", -.06, .15, .085, .10, .03), ("spark_b", .10, -.17, .045, .05, .045)):
        q = [E0 + V(cx + rx * np.sin(t), cy + ry * np.cos(t), f_(cx + rx * np.sin(t), cy + ry * np.cos(t)) + o) for t in np.arange(16) * np.pi / 8]; m.face(part, *q, out=(0, 0, 1))
a.shape("rim", paint(skull, lambda p: (lambda x, y: np.maximum(np.abs(y + .46 - .5 * x * x + .06 * np.abs(np.sin(x * 14))) - .018, np.abs(x) - .20))(p[..., 0], p[..., 1] - HC[1]) + 9 * (p[..., 2] < HC[2]), .024), *HB, .014, "head", .4)
a.shape("cheek", paint(skull, lambda p: np.hypot((np.abs(p[..., 0]) - .80) / 1.2, p[..., 1] - HC[1] + .36) - .13 + 9 * (p[..., 2] < HC[2]), .020), *HB, .018, "head", .4)
# the shell: two halves, pointed above, that hang over its brow
shell0 = lambda p: (lambda q: smin(ell(q, (0, .10, -.12), (1.40, 1.22, 1.32)), cap(q, (0, .9, -.35), (0, 1.75, -.95), .62, .06), .35))(p - HC)
lip = lambda p: (lambda q: q[..., 2] * .80 - q[..., 1] * .75 - .02 - .11 * np.sin(np.arctan2(q[..., 0], q[..., 1]) * 6 + 1) * ss(.2, .5, np.abs(q[..., 0])))(p - HC)       # everything in front of and below this is open
ribs = lambda p: .045 * np.abs(np.sin(np.arctan2(p[..., 0], p[..., 2] - HC[2] + .3) * 9)) + .01 * np.sin(p[..., 1] * 21)
a.shape("shell", lambda p: smax(most(shell0(p) - ribs(p), -(shell0(p) + .10), .02 - p[..., 0] + .03 * np.sin(p[..., 1] * 9)), lip(p), .04), *HB, .028, "hood_", .4, True)
for k, s in (("l", 1), ("r", -1)): a.bone("hood_" + k, "head", (s * .9, HC[1] - .5, HC[2] - .9))
a.shape("shell_b", lambda p: most(np.abs(shell0(p) - .05) - .055, np.abs(lip(p) + .06) - .055, .02 - p[..., 0]), *HB, .022, "hood_", .4, True)
# ---- the sprout ---------------------------------------------------------------------------------------------------------------------
S0 = HC + V(0, 1.05, .25); SP = [S0 - V(0, .4, 0), S0 + V(.05, .55, .10), S0 + V(-.10, 1.15, .05), S0 + V(.10, 1.75, .20)]; w = a.limb(["sprout0", "sprout1"], "head", [SP[0], SP[1], SP[3]])
a.shape("leaf", lambda p: rope(p, [at(c) for c in SP], [.15, .11, .09, .07], .03, 8), *around(SP, .3), .022, w, .4)
def petal(m, part, c, d, n, l, w, bend, seg=8):
    """A leaf or a petal of flat faces from c towards d, with its upper side towards n."""
    d = unit(*d); n = unit(*(V(*n) - d * (V(*n) @ d))); s = np.cross(n, d); c = V(*c); rows = []
    for i in range(seg + 1): t = i / seg; b = c + d * l * t + n * bend * l * np.sin(t * np.pi * .85) - n * bend * .9 * l * t * t; h = w * np.sin(np.pi * min(1, t * .97 + .03)) ** .75 * (1 - .25 * t); rows.append([b - s * h + n * .16 * h, b, b + s * h + n * .16 * h])
    for r0, r1 in zip(rows, rows[1:]):
        for j in (0, 1):
            for f in (1, -1): m.face(part, *[c_ + n * .012 * f for c_ in (r0[j], r0[j + 1], r1[j + 1], r1[j])], out=n * f)
for s in (-1, 1): m = a.faces("sprout1"); petal(m, "leaf", SP[3], (s * 1., .42, .15), (0, 1, .2), 1.75, .52, .22); m.tube("vein", [SP[3], SP[3] + V(s * .7, .42, .15), SP[3] + V(s * 1.35, .40, .2)], [.05, .03, .01], 4)
# ---- the hood of petals behind its head, shut until it opens ---------------------------------------------------------------------------
for i in range(11):
    t = (i - 5) * .50; n = f"petal{i}"; c = HC + V(0, .1, -1.15); a.bone(n, "head", c); m = a.faces(n); d = V(np.sin(t), np.cos(t), -.12); L0 = 4.3 - .16 * abs(i - 5); petal(m, "petal" if i % 2 else "petal_b", c + d * .5 + V(0, 0, -.06 * (i % 2)), d, (0, 0, 1), L0, .98, .16, 10); m.tube("lamp", [c + d * .6 + V(0, 0, .10), c + d * L0 * .55 + V(0, 0, .42), c + d * L0 * .80 + V(0, 0, .40)], [.07, .045, .01], 4); orb(m, "lamp", c + d * L0 * .82 + V(0, 0, .42), .11, 8)
m = a.faces("body")
for i in range(12): t = i * np.pi / 6 + .15; d = V(np.sin(t), -.75, np.cos(t) * .9); petal(m, "leaf", V(np.sin(t) * .30, 5.45, .68 + np.cos(t) * .30), d, (np.sin(t) * .7, 1, np.cos(t) * .7), 1.25 if i % 2 else .95, .30, .22)      # a collar of leaves
hz = next(z for z in np.linspace(2.5, 0, 500) if body(V(0, 4.35, z)[None])[0] < 0); a.bone("heart", "body", (0, 4.35, hz + .03)); m = a.faces("heart")
m.tube("lamp2", [V(np.sin(t) * .048 * t, 4.35 + np.cos(t) * .048 * t, next(z for z in np.linspace(2.5, -1, 500) if body(V(np.sin(t) * .048 * t, 4.35 + np.cos(t) * .048 * t, z)[None])[0] < 0) + .03) for t in np.linspace(.2, 11, 60)], .040, 5)          # a spiral of light on its breast: nobody has drawn it before
a.write()

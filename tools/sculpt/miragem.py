"""Design for Hod: Miragem, a coyote on legs as thin as rain. Nobody has seen its feet touch the ground. It carries a moon that is not the moon.
In units of ten metres, ground at 0. Writes godot/showcase/miragem.glb."""
from canids import *
a = Aspect("miragem"); a.bone("root", None, (0, 0, 0)); a.bone("body", "root", (0, 6.0, 0)); rng = np.random.default_rng(3)
a.bone("neck", "body", (0, 6.5, 1.25)); flow = follow(["body", "neck"], [(0, 6.0, -2), (0, 6.5, 1.25), (0, 6.9, 2.4)], .5)
def trunk(p):
    d = smin(ell(p, (0, 6.05, .75), (.62, .98, .95)), ell(p, (0, 6.35, -1.45), (.50, .66, .80)), .7); d = smin(d, cap(p, (0, 6.55, .6), (0, 6.55, -1.3), .42, .40), .35); d = smin(d, cap(p, (0, 6.55, 1.0), (0, 6.95, 2.35), .56, .36), .35); q = sx(p)
    return smin(smin(d, ell(q, (.42, 5.75, .95), (.28, .72, .44)), .2), ell(q, (.34, 6.05, -1.55), (.28, .70, .50)), .2)
hide = lambda p: trunk(p) - fur(turn_(p, 0, .9, .85) + p[..., 2] * .3, p[..., 1] + .5 * p[..., 2], .30, .62, .20) * ss(.1, .9, p[..., 2]) - fur(turn_(p, 0, 0, 1.) + p[..., 2] * .8, p[..., 1] - .4 * p[..., 2], .26, .42, .05) * ss(.9, .1, p[..., 2])
BX = ((-1.3, 4.6, -2.7), (1.3, 8, 3.1)); edge = lambda p: 6.15 + .22 * np.sin(p[..., 2] * 2.6 + 1) + .10 * np.sin(p[..., 2] * 9 + p[..., 0] * 5) - .15 * p[..., 2]
a.shape("fur", lambda p: np.maximum(hide(p), p[..., 1] - edge(p)), *BX, .034, flow, .4); a.shape("night", lambda p: np.maximum(hide(p), edge(p) - p[..., 1]), *BX, .034, flow, .4)
m = a.faces(flow)
for k in range(130):
    s = rng.choice((-1, 1)); y, z = rng.uniform(6.2, 7.4), rng.uniform(-2.2, 2.4); x = next((x for x in np.linspace(1.2, 0, 90) if hide(V(x * s, y, z)[None])[0] < 0), None)
    if x is not None and y > edge(V(x, y, z)) + .06: orb(m, "star", (x * s, y, z), rng.uniform(.012, .045), 6)
for n, P in (("fore", [(.44, 5.7, .95), (.62, 4.0, 1.25), (.58, 1.9, .85), (.66, .10, 1.25)]), ("hind", [(.36, 6.0, -1.55), (.62, 4.3, -.95), (.56, 2.6, -2.05), (.66, .10, -1.75)])):
    w = a.limbs([n + "0_", n + "1_", n + "2_"], "body", P); leg = lambda p, P=P: rope(p, P, [.34, .125, .095, .035], .05, 8) - fur(turn_(p, P[0][0], P[0][2], .3), p[..., 1], .13, .4, .06) * ss(3.6, 5.0, p[..., 1]) - .06 * np.exp(-((p[..., 1] - P[1][1]) / .16) ** 2) - .045 * np.exp(-((p[..., 1] - P[2][1]) / .13) ** 2)
    B = around(P, .55); cutl = lambda p: p[..., 1] - 3.3 - .3 * np.sin(p[..., 0] * 14 + p[..., 2] * 11)
    a.shape("fur", lambda p, leg=leg: np.maximum(leg(p), -cutl(p)), *B, .026, w, .35, True); a.shape("haze", lambda p, leg=leg: np.maximum(leg(p), cutl(p)), *B, .022, w, .35, True)
    m = a.faces(w, True)
    for k in range(4): c = V(*P[3]) + V(0, .02, 0); r_ = .28 + .26 * k; m.tube("ring", [c + V(r_ * np.sin(t), 0, r_ * np.cos(t)) for t in np.linspace(0, 2 * np.pi, 25)], .020 - .003 * k, 4)
brush(a, [(0, 6.4, -2.1), (0, 6.3, -2.9), (.15, 5.4, -3.6), (0, 4.2, -3.8), (-.2, 3.0, -3.4)], [.20, .38, .55, .46, .04], ["tail0", "tail1", "tail2"], tip="night", h=.040, cut=.55)
h = Head(a, "head", "neck", (0, 7.15, 2.75), .98, axes(0, .20), long=1.22, ear=1.05, wool=1.2).make()
c = h.out((0, -.30, 1.32)); a.bone("moon", "head_jaw", c); m = a.faces("moon"); orb(m, "moon", c, .46, 24)
for r_, t0 in ((.66, .4), (.80, -.5)): m.tube("ring", [V(*c) + V(r_ * np.sin(t), r_ * np.sin(t0) * np.cos(t), r_ * np.cos(t0) * np.cos(t)) for t in np.linspace(0, 2 * np.pi, 37)], .018, 4)
for i, (x, yaw) in enumerate(((1.9, .55), (-1.9, -.55), (3.2, .9), (-3.2, -.9))):         # what you see is not where it is
    Head(a, f"echo{i}", "neck", (x, 7.5 + .5 * (i > 1), 1.9 - .6 * (i > 1)), .98, axes(yaw, .1), long=1.22, ear=1.05, h=.045, parts={k: "ghost" for k in ("fur", "cream", "dark", "inner", "teeth", "mouth")}).make()
a.bone("halo", "body", (0, 7.6, -.8)); halo(a.faces("halo"), (0, 7.6, -.8), 2.7, 8); a.write()

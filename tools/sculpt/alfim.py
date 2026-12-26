"""Sculpts Alfim, the last of all bosses on the ways of Restore, Rule and Live together: an angel that is the end and the beginning of everything.
It has no face. One half of it is the first morning, the other the last night, and gold holds them together. Two rings run through each other above it, wings stand where its legs would be, and between its hands turns a thing that is a sun on one side and nothing on the other. Small planets go round it, because the galaxy is its own. When it opens, the wings before its head part, and there is only an eclipse.
In units of twelve metres, with the ground at 0. Writes godot/showcase/alfim.glb. Usage: python tools/sculpt/alfim.py
"""
from finals import *

a = Aspect("alfim"); a.bone("root", None, (0, 0, 0)); a.bone("body", "root", (0, 6.3, 0)); a.bone("chest", "body", (0, 7.6, 0)); a.bone("neck", "chest", (0, 9.3, -.05)); a.bone("head", "neck", (0, 10.1, .05)); rng = np.random.default_rng(12)
SIDE = (("l", 1, "ivory", "gold", "pearl"), ("r", -1, "night", "violet", "dusk")); mir = lambda s, c: V(c[0] * s, c[1], c[2])
# ---- the body, like a statue that somebody has not finished; day on its left, night on its right ----------------------
def trunk(p):
    q = sx(p); d = smin(ell(p, (0, 8.55, -.02), (1.06, .84, .64)), cap(p, (0, 8.0, 0), (0, 6.8, 0), .60, .47), .35); d = smin(d, ell(p, (0, 6.25, -.02), (.74, .66, .60)), .35); d = smin(d, ell(q, (.42, 8.62, .34), (.46, .36, .30)), .14)
    d = smin(d, cap(q, (.35, 9.15, -.08), (1.12, 9.02, -.08), .26, .34), .22); d = smin(d, cap(p, (0, 9.0, -.06), (0, 10.1, .02), .30, .21), .18)
    return d
seam = lambda p: p[..., 0] + .16 * np.sin(p[..., 1] * 2.3 + p[..., 2]) + .07 * np.sin(p[..., 1] * 6.1 + 1) + .05 * np.sin(p[..., 2] * 9)
fl = follow(["body", "chest", "neck"], [(0, 5.4, 0), (0, 7.6, 0), (0, 9.3, 0), (0, 10.2, 0)], .5); B = ((-1.7, 5.4, -1.0), (1.7, 10.4, 1.1))
a.shape("ivory", lambda p: np.maximum(trunk(p), .02 - seam(p)), *B, .030, fl, .4); a.shape("night", lambda p: np.maximum(trunk(p), seam(p) + .02), *B, .030, fl, .4); a.shape("gold", lambda p: np.maximum(trunk(p) - .012, np.abs(seam(p)) - .030), *B, .024, fl, .4)
veins = [paint(trunk, lambda p, k=k: most(np.abs(p[..., 1] - (6.6 + k * .55) - .5 * np.abs(p[..., 0]) * (1 if k % 2 else -.6) - .10 * np.sin(np.abs(p[..., 0]) * 9 + k)) - .016, np.abs(seam(p)) - .32 - .16 * (k % 3)), .022) for k in range(5)]
a.shape("gold", lambda p: least(*[v(p) for v in veins]), *B, .022, fl, .4)
# ---- no face: an eclipse, and wings that keep it covered ---------------------------------------------------------------
HC = V(0, 10.75, .12); a.shape("void", lambda p: ell(p, HC, (.54, .64, .54)), HC - .8, HC + .8, .030, "head", .4)
a.bone("corona", "head", HC); m = a.faces("corona"); m.tube("lamp", [HC + V(.62 * np.sin(t), .74 * np.cos(t), .02) for t in np.linspace(0, 2 * np.pi, 41)], .035, 6)
for k in range(20): t = k * np.pi / 10; d = V(np.sin(t), np.cos(t) * 1.15, 0); m.tube("lamp", [HC + d * .64, HC + d * (1.25 if k % 2 == 0 else .92)], [.022, .002], 4)
for q, s, feather, tip, rib in SIDE:
    for i in range(3):
        b = HC + mir(s, (.70, .42 - .42 * i, -.02 - .03 * i)); n = f"lid{i}_{q}"; a.bone(n, "head", b); m = a.faces(n); d = mir(s, (-.85, .75 - .62 * i, .55)); blade(m, feather, b, d, mir(s, (.55, .1, 1)), 1.42 - .12 * i, .36, .34, 8, "gold", tip)
    for i in range(3): m = a.faces("head"); b = HC + mir(s, (.48 - .1 * i, .20 + .16 * i, -.28)); blade(m, feather, b, mir(s, (.95 - .30 * i, .55 + .30 * i, -.45)), (0, 0, 1), 1.0 + .35 * i, .24, .10, 7, "gold", tip)
# ---- two rings through each other -----------------------------------------------------------------------------------------
for q, s, c1, c2, rib in SIDE:
    C = V(s * 1.25, 13.6, -1.0); n = "ring_" + q; a.bone(n, "head", C); m = a.faces(n); M = frame((s * .55, 0, 1)); R = 2.30; pt = lambda t, r, z=0.: C + M @ V(np.sin(t) * r, np.cos(t) * r, z); T = np.linspace(0, 2 * np.pi, 73)
    p1, p2 = ("gold", "lamp") if s > 0 else ("dusk", "violet_l"); m.tube(p1, [pt(t, R) for t in T], .135, 8); m.tube(p2, [pt(t, R - .24) for t in T], .032, 5)
    for k in range(24): t = k * np.pi / 12; l = .62 if k % 6 == 0 else .34 if k % 2 == 0 else .18; crystal(m, (p1, p1), [pt(t, R + .14), pt(t, R + .20), pt(t, R + .16 + l)], [.02, .07, 0], 4)
# ---- wings: rows of long feathers on a bent arm ---------------------------------------------------------------------------------
for q, s, feather, tip, rib in SIDE:
    up_ = [mir(s, c) for c in ((.55, 8.9, -.45), (2.3, 11.0, -1.0), (4.9, 12.9, -1.3), (7.9, 13.6, -1.1), (10.0, 12.6, -.7))]
    # the feathers must hang on the lower side of the arm on both sides, so the face is turned with the side
    wing(a, [f"wing0_{q}", f"wing1_{q}"], "chest", up_, feather, tip, rib, 30, [2.6, 4.0, 5.0, 5.6, 5.0], (0, 0, s), (-.15, 1.05), .42)
    lo_ = [mir(s, c) for c in ((.50, 8.0, -.50), (2.2, 7.9, -1.3), (4.6, 7.2, -1.7), (6.6, 5.6, -1.5))]
    wing(a, [f"wingb0_{q}", f"wingb1_{q}"], "chest", lo_, feather, tip, rib, 20, [1.8, 2.8, 3.3, 3.0], (0, 0, s), (.0, 1.0), .36)
    for i, (az, out, low, up_t, l) in enumerate(((.30, 2.1, 5.2, .3, 1.35), (.95, 3.6, 4.6, 1.2, 1.55), (1.75, 4.6, 3.7, 1.9, 1.65), (2.60, 3.4, 4.9, .8, 1.45))):              # where legs would be
        d = V(np.sin(az) * s, 0, np.cos(az)); b = V(0, 6.1, -.02) + d * V(.48, 0, .38); P = [b, b + d * out * .16 + V(0, -low * .36, 0), b + d * out * .48 + V(0, -low * .78, 0), b + d * out * .86 + V(0, -low * .92, 0), b + d * out * 1.25 + V(0, -low * .92 + up_t, 0)]
        wing(a, [f"leg{i}0_{q}", f"leg{i}1_{q}"], "body", P, feather, tip, rib, 17, [.55, .95, 1.2 * l, 1.55 * l, 1.9 * l], d * .9 + V(0, .45, 0), (.55, 1.10), .36, True, ((1., 1., 0.), (.55, .95, .07)))
# ---- arms, and between the hands the end and the beginning ---------------------------------------------------------------------------
    A = [mir(s, c) for c in ((1.12, 9.02, -.08), (2.05, 7.75, .55), (1.42, 7.35, 1.95))]; w = a.limb([f"arm0_{q}", f"arm1_{q}"], "chest", A)
    a.shape(feather, lambda p, A=A: smin(rope(p, [at(c) for c in A], [.33, .235, .165], .05, 8), ell(p, at((A[0] * .6 + A[1] * .4)), (.32, .40, .32)), .15), *around(A, .5), .028, w, .4); m = a.faces(w)
    for t_ in (.30, .72, .94): p, d = along(A, t_); r = np.interp(t_, [0, .5, 1], [.36, .27, .19]); m.tube("gold", [p - d * .05, p + d * .05], r * 1.12, 12)
    f, bx = hand_of(A[2] + mir(s, (-.05, -.05, .30)), mir(s, (-.62, -.18, 1.)), mir(s, (.75, -.75, .25)), .80, .55, .85); a.bone(f"hand_{q}", f"arm1_{q}", A[2]); a.shape(feather, f, *bx, .024, f"hand_{q}", .4)
OC = V(0, 7.55, 3.0); a.bone("orb", "chest", OC); m = a.faces("orb"); a.shape("sun", lambda p: np.maximum(L(p - OC) - .62, .015 - (p[..., 0] - OC[0]) - .12 * np.sin((p[..., 1] - OC[1]) * 5)), OC - .8, OC + .8, .030, "orb", .4); a.shape("void", lambda p: np.maximum(L(p - OC) - .62, .015 + (p[..., 0] - OC[0]) + .12 * np.sin((p[..., 1] - OC[1]) * 5)), OC - .8, OC + .8, .030, "orb", .4)
for r, t in ((.92, .5), (1.12, -.6)): M = frame((np.sin(t), .7, np.cos(t))); m.tube("lamp", [OC + M @ V(np.sin(u), np.cos(u), 0) * r for u in np.linspace(0, 2 * np.pi, 41)], .022, 5)
# ---- it owns the galaxy: small planets on their ways round it -------------------------------------------------------------------------
PC = V(0, 8.2, 0)
for i, (r, tilt, t0, k, c1, c2, extra) in enumerate(((6.4, (.16, .10), .5, .50, "coral", "peach", ""), (8.4, (-.20, .16), 5.5, .78, "teal", "foam", "ring"), (8.4, (-.20, .16), 2.4, .34, "dusk", "violet", ""), (10.6, (.10, -.24), .95, .62, "blue", "foam", "moon"), (10.6, (.10, -.24), 3.9, .46, "gold", "peach", ""), (12.8, (-.10, -.10), 5.95, .95, "violet", "coral", "ring"), (12.8, (-.10, -.10), 2.0, .55, "ivory", "pearl", "moon"), (15.0, (.20, .06), .15, .70, "peach", "gold", ""), (15.0, (.20, .06), 3.2, .85, "teal", "blue", "ring"))):
    k *= .62; N = unit(np.sin(tilt[0]), 1, np.sin(tilt[1])); X = unit(*np.cross(N, V(0, 0, 1))); Z = np.cross(X, N); on = lambda t, r=r, X=X, Z=Z: PC + (X * np.sin(t) + Z * np.cos(t)) * r; c = on(t0); a.bone(f"way{i}", "root", PC); a.bone(f"planet{i}", f"way{i}", c); L_ = unit(.3, 1, .15 * (-1) ** i); n = f"planet{i}"
    ball = lambda p, c=c, k=k: L(p - c) - k; band = lambda p, c=c, k=k, L_=L_, i=i: (lambda u: np.sin(u * (6 + i % 3 * 2) + i + .35 * np.sin((p[..., 0] - c[0]) * 5 / k + i)) - .25)((p - c) @ L_ / k)
    a.shape(c1, lambda p, b=ball, g=band: np.maximum(b(p), g(p) * .08), c - k - .1, c + k + .1, k / 16, n, .4); a.shape(c2, lambda p, b=ball, g=band: np.maximum(b(p) + .004, -g(p) * .08), c - k - .1, c + k + .1, k / 16, n, .4); m = a.faces(n); M = frame(L_, (1, 0, 0))
    if extra == "ring":
        for j, (q0, q1, part) in enumerate(((1.35, 1.62, "gold"), (1.70, 2.05, "pearl"))):
            T = np.linspace(0, 2 * np.pi, 41); q = [[c + M @ V(np.cos(t), np.sin(t), 0) * k * r_ for t in T] for r_ in (q0, q1)]
            for u in range(40): [m.face(part, *[x + M[:, 2] * .008 * f for x in (q[0][u], q[1][u], q[1][u + 1], q[0][u + 1])], out=M[:, 2] * f) for f in (1, -1)]
    if extra == "moon": orb(m, "pearl", c + M @ V(1.5, .6, .3) * k, k * .24, 14)
    if i in (0, 1, 3, 5, 7):                              # the way itself, a line as thin as a hair, with dust on it
        m = a.faces("root"); m.tube("lamp", [on(t) for t in np.linspace(0, 2 * np.pi, 121)], .012, 3); [orb(m, "lamp", on(t) + rng.normal(0, .12, 3), rng.uniform(.012, .035), 5) for t in rng.uniform(0, 2 * np.pi, 46)]
a.write()

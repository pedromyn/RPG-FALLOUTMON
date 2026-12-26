"""Sculpts Alfim, the last of all bosses on the ways of Restore, Rule and Live together: an angel that is the end and the beginning of everything.
It has no face. One half of it is the first morning, the other the last night, and gold holds them together. Two rings run through each other above it, wings stand where its legs would be, and between its hands turns a thing that is a sun on one side and nothing on the other. When it opens, the wings before its head part, and there is only an eclipse.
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
def wing(names, up, P, feather, tip, rib, count, lengths, face_n, spread, w, both_sides=False, rows=((1., 1., 0.), (.62, .9, .10), (.34, .85, .19))):
    fw = a.limb(names, up, [P[0], P[len(P) // 2], P[-1]]); n = V(*face_n); m = a.faces(fw); m.tube(feather, [along(P, t)[0] for t in np.linspace(0, 1, 14)], np.linspace(.26, .07, 14), 8)
    for k, (rl, rw, lift) in enumerate(rows):
        N = max(4, int(count * (1 - .15 * k)))
        for i in range(N):
            t = (i + .5) / N; p, d = along(P, t); l = np.interp(t, np.linspace(0, 1, len(lengths)), lengths) * rl * (1 + .05 * np.sin(i * 2.7)); g = np.interp(t, [0, 1], spread)
            for sg in ((1, -1) if both_sides else (1,)): x = unit(*np.cross(d, n)) * sg; nn = unit(*np.cross(x, d)) * sg; e = unit(*(x * np.cos(g) + d * np.sin(g))); blade(m, feather if k < 2 else rib, p + nn * lift - e * .1, e, nn, l, w * rw * (.75 + .1 * l), .10, 6, "gold" if k == 0 and i % 2 == 0 else None, tip if k < 2 else None)
for q, s, feather, tip, rib in SIDE:
    up_ = [mir(s, c) for c in ((.55, 8.9, -.45), (2.3, 11.0, -1.0), (4.9, 12.9, -1.3), (7.9, 13.6, -1.1), (10.0, 12.6, -.7))]
    # the feathers must hang on the lower side of the arm on both sides, so the face is turned with the side
    wing([f"wing0_{q}", f"wing1_{q}"], "chest", up_, feather, tip, rib, 30, [2.6, 4.0, 5.0, 5.6, 5.0], (0, 0, s), (-.15, 1.05), .42)
    lo_ = [mir(s, c) for c in ((.50, 8.0, -.50), (2.2, 7.9, -1.3), (4.6, 7.2, -1.7), (6.6, 5.6, -1.5))]
    wing([f"wingb0_{q}", f"wingb1_{q}"], "chest", lo_, feather, tip, rib, 20, [1.8, 2.8, 3.3, 3.0], (0, 0, s), (.0, 1.0), .36)
    for i, (az, out, low, up_t, l) in enumerate(((.30, 2.1, 5.2, .3, 1.35), (.95, 3.6, 4.6, 1.2, 1.55), (1.75, 4.6, 3.7, 1.9, 1.65), (2.60, 3.4, 4.9, .8, 1.45))):              # where legs would be
        d = V(np.sin(az) * s, 0, np.cos(az)); b = V(0, 6.1, -.02) + d * V(.48, 0, .38); P = [b, b + d * out * .16 + V(0, -low * .36, 0), b + d * out * .48 + V(0, -low * .78, 0), b + d * out * .86 + V(0, -low * .92, 0), b + d * out * 1.25 + V(0, -low * .92 + up_t, 0)]
        wing([f"leg{i}0_{q}", f"leg{i}1_{q}"], "body", P, feather, tip, rib, 17, [.55, .95, 1.2 * l, 1.55 * l, 1.9 * l], d * .9 + V(0, .45, 0), (.55, 1.10), .36, True, ((1., 1., 0.), (.55, .95, .07)))
# ---- arms, and between the hands the end and the beginning ---------------------------------------------------------------------------
    A = [mir(s, c) for c in ((1.12, 9.02, -.08), (2.05, 7.75, .55), (1.42, 7.35, 1.95))]; w = a.limb([f"arm0_{q}", f"arm1_{q}"], "chest", A)
    a.shape(feather, lambda p, A=A: smin(rope(p, [at(c) for c in A], [.33, .235, .165], .05, 8), ell(p, at((A[0] * .6 + A[1] * .4)), (.32, .40, .32)), .15), *around(A, .5), .028, w, .4); m = a.faces(w)
    for t_ in (.30, .72, .94): p, d = along(A, t_); r = np.interp(t_, [0, .5, 1], [.36, .27, .19]); m.tube("gold", [p - d * .05, p + d * .05], r * 1.12, 12)
    f, bx = hand_of(A[2] + mir(s, (-.05, -.05, .30)), mir(s, (-.62, -.18, 1.)), mir(s, (.75, -.75, .25)), .80, .55, .85); a.bone(f"hand_{q}", f"arm1_{q}", A[2]); a.shape(feather, f, *bx, .024, f"hand_{q}", .4)
OC = V(0, 7.55, 3.0); a.bone("orb", "chest", OC); m = a.faces("orb"); a.shape("sun", lambda p: np.maximum(L(p - OC) - .62, .015 - (p[..., 0] - OC[0]) - .12 * np.sin((p[..., 1] - OC[1]) * 5)), OC - .8, OC + .8, .030, "orb", .4); a.shape("void", lambda p: np.maximum(L(p - OC) - .62, .015 + (p[..., 0] - OC[0]) + .12 * np.sin((p[..., 1] - OC[1]) * 5)), OC - .8, OC + .8, .030, "orb", .4)
for r, t in ((.92, .5), (1.12, -.6)): M = frame((np.sin(t), .7, np.cos(t))); m.tube("lamp", [OC + M @ V(np.sin(u), np.cos(u), 0) * r for u in np.linspace(0, 2 * np.pi, 41)], .022, 5)
a.write()

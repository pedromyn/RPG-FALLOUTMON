"""Sculpts Pranto, who stands between you and something new: everything the old world mourned and never buried, in one heap.
Shrouds with nobody in them have sunk into each other until none can get out. Where a face would be each has a hole, and ink runs from it. From the middle rises the largest, with the broken wings and the broken halo of an angel that nobody called back; threads and thin limbs feel for a way out on one side only. When it opens, its breast parts on an eye of amber, and an ember lights in every hood.
In units of twelve metres, with the ground at 0. Writes godot/showcase/pranto.glb. Usage: python tools/sculpt/pranto.py
"""
from finals import *

a = Aspect("pranto", light=.4); a.bone("root", None, (0, 0, 0)); a.bone("heap", "root", (0, 0, 0)); rng = np.random.default_rng(31)
# ---- the heap: low and wide, like wax that has run down ----------------------------------------------------------------------
def heap(p):
    d = smin(ell(p, (.2, .6, -.3), (6.6, 3.3, 4.0)), ell(p, (-4.6, .3, .5), (4.4, 2.3, 3.1)), .9); d = smin(d, ell(p, (4.8, .3, .3), (3.6, 1.9, 2.8)), .9); d = smin(d, ell(p, (.4, 3.0, -.6), (2.6, 2.2, 2.0)), .9)
    an = np.arctan2(p[..., 0] - .2, p[..., 2]); return (d - .13 * np.sin(an * 23 + 1.3 * np.sin(p[..., 1] * 1.6)) * ss(4.5, .4, p[..., 1]) - .07 * np.sin(an * 51 + p[..., 1] * 2) - (.9 + .5 * np.sin(an * 7 + 1)) * ss(.7, -.1, p[..., 1])) * .6
a.shape("ash_b", lambda p: smax(heap(p), -p[..., 1] - .3, .05), (-11.5, -.35, -6.8), (11.0, 5.8, 6.6), .085, "heap", .4)
# ---- one shroud: a body like a statue under a sheet, a hood, and nobody ------------------------------------------------------------
def shroud(q, sd, arms=False):
    an = np.arctan2(q[..., 0], q[..., 2]); y = q[..., 1]
    d = smin(rope(q, [(0, -.7, 0), (0, .5, .02), (0, 1.25, 0), (0, 1.75, .02)], [.62, .50, .36, .17], .1, 6), ell(q, (0, 1.36, -.02), (.52, .24, .30)), .14); d = smin(d, ell(q, (0, 2.02, .07), (.29, .38, .32)), .10)
    d = d - (.045 * np.sin(an * 9 + sd + 1.2 * np.sin(y * 2 + sd)) + .02 * np.sin(an * 21 + y * 3)) * ss(1.5, .6, y); d = d - .014 * np.sin(an * 13 + sd) * ss(1.6, 1.9, y)
    return smax(d, -ell(q, (0, 1.97, .37), (.185, .275, .26)), .03)
n_ = 0
def figure(c, d, k, part, up="heap", face_=None, ember=.055, arms=0, h=.034):
    """Puts one at c, leaning along d, k times as large, its hood turned to face_."""
    global n_; name = f"f{n_}"; sd = n_ * 1.7; n_ += 1; c = V(*c); d = unit(*d); face = V(*(face_ or (rng.normal(0, .7), -.2, 1.))); f = unit(*(face - d * (face @ d))); M = np.stack([np.cross(d, f), d, f], 1); o = lambda x, y, z: c + M @ V(x, y, z) * k; into = lambda p: (p - c) @ M / k; a.bone(name, up, c)
    box = around([o(x, y, z) for x in (-.72, .72) for y in (-.9, 2.5) for z in (-.72, .72)], .05); a.shape(part, lambda p: shroud(into(p), sd) * k * .8, *box, h * k, name, .4)
    a.shape("void", lambda p: ell(into(p), (0, 1.97, .20), (.20, .29, .24)) * k, o(0, 1.97, .2) - .45 * k, o(0, 1.97, .2) + .45 * k, .035 * k, name, .3); m = a.faces(name); orb(m, "ember", o(0, 1.98, .43), ember * k, 8)
    for j in range(4):                                 # the ink runs down over the sheet and hangs from it
        x0 = rng.uniform(-.15, .15); l = rng.uniform(.5, 1.7); Y = np.linspace(1.80 + .05 * abs(x0), 1.80 - l, 14); X = x0 + .05 * np.sin(Y * 5 + j) + np.linspace(0, .25 * x0, 14); Z = np.linspace(.9, 0, 120); P = V(0, 0, 0) + np.stack([np.repeat(X, 120), np.repeat(Y, 120), np.tile(Z, 14)], 1); hit = (shroud(P, sd) < .0).reshape(14, 120); z = np.where(hit.any(1), Z[hit.argmax(1)], .3) + .012
        w = rng.uniform(.018, .040); m.tube("ink", [o(x, y, z_) for x, y, z_ in zip(X, Y, z)], np.array([w * (1.3 - .7 * i / 13 + (.5 if i == 12 else 0)) for i in range(14)]) * k, 5)
    for j in range(arms):                                # a limb like a root, held out to nobody
        s = 1 if (j + n_) % 2 else -1; A = [o(s * .42, 1.35, .05), o(s * rng.uniform(.8, 1.1), rng.uniform(1.2, 1.8), .45), o(s * rng.uniform(.6, 1.3), rng.uniform(1.6, 2.6), rng.uniform(.9, 1.5))]; way = A[2] - A[1]
        g, bx = hand_of(A[2] + unit(*way) * .12 * k, way, V(rng.normal(), 1, rng.normal()), .34 * k, .55, .55); a.shape("bark", lambda p, A=A, g=g: smin(rope(p, [at(x) for x in A], [.13 * k, .075 * k, .05 * k], .04, 8), g(p), .05 * k), tuple(np.minimum(at(np.min(A, 0) - .2 * k), bx[0])), tuple(np.maximum(at(np.max(A, 0) + .2 * k), bx[1])), .022 * k + .008, name, .4)
    return name, o, M
TINT = ("ash", "ash_b", "bone", "ash", "ash_d")
def top(x, z):
    Y = np.linspace(6, 0, 200); v = heap(np.stack([np.full(200, x), Y, np.full(200, z)], 1)); return Y[(v < 0).argmax()] if (v < 0).any() else .2
spots = [(x + rng.normal(0, .25), z + rng.normal(0, .2)) for z, xs in ((3.9, np.linspace(-6.2, 6.0, 8)), (3.0, np.linspace(-7.6, 7.4, 10)), (2.1, np.linspace(-4.4, 4.6, 7)), (.9, np.linspace(-8.2, 8.0, 10)), (-1.0, np.linspace(-6.8, 6.8, 7)), (-3.0, np.linspace(-4.5, 4.5, 4))) for x in xs if not (abs(x - .4) < 1.7 and -2 < z < 1.6)]
for i, (x, z) in enumerate(spots):
    y = top(x, z); away = V(x * .16, 0, z * .22); figure((x, y - .15, z), away * .75 + V(rng.normal(0, .30), rng.uniform(1.0, 1.8), rng.normal(0, .15)), rng.uniform(.95, 1.45) * (1.2 if z < 2.5 else .95), TINT[i % 5], arms=(i % 3 == 0) + (i % 7 == 0), face_=(x * .06 + rng.normal(0, .30), rng.uniform(-.5, .15), 1.))
for x, z, dx, k in ((-3.4, 4.6, -.4, 1.0), (1.8, 5.0, .3, .9), (5.6, 4.3, .9, 1.0)): figure((x, .35, z), (dx, .22, 1.), k, "bone", arms=2, face_=(0, 1., .3))      # those who have crawled out of it, almost
# ---- the largest, in the middle: what is left of an angel -------------------------------------------------------------------------------
a.bone("tall", "heap", (.4, 3.6, -.4)); K = 3.5; name, o, M = figure((.4, 3.9, -.4), (-.05, 1., .04), K, "ash", "tall", (0, -.14, 1.), .05, 0, .020); BIG = name
SL = lambda q: ell(q, (0, .98, .36), (.13, .42, .34)); a.shape("void", lambda p: SL((p - o(0, 0, 0)) @ M / K) * K, o(-.3, .4, 0), o(.3, 1.6, .8), .05, name, .4)      # the slit in its breast
EC = o(0, .98, .56); a.bone("eye", name, EC); m = a.faces("eye")
for i, r in enumerate((1.20, .98, .78, .60)): m.face("ring_a" if i % 2 == 0 else "ring_b", *[EC + M @ V(np.sin(t) * r * (1 + .04 * np.sin(t * 5 + i)), np.cos(t) * r * 1.25, .05 + .03 * i) for t in np.linspace(2 * np.pi, 0, 40, False)], out=M[:, 2])
orb(m, "amber", EC + M[:, 2] * .10, .46, 16); crystal(m, ("void", "void"), [EC + M @ V(0, -.42, .50), EC + M @ V(0, 0, .60), EC + M @ V(0, .42, .50)], [.01, .10, 0], 6)
for s, up_ in ((1, .25), (-1, -.1)):                         # two long arms: one to its hood, one hanging over the others
    A = [o(s * .44, 1.36, .02), o(s * .92, .85, .42), o(s * .34, 1.42, .74)] if s > 0 else [o(s * .44, 1.36, .02), o(s * 1.05, .75, .35), o(s * 1.20, -.15, .95)]
    w = a.limb([f"arm0_{s}", f"arm1_{s}"], name, A); a.shape("ash", lambda p, A=A: rope(p, [at(c) for c in A], [.46, .30, .17], .08, 9) - .03 * np.sin(p[..., 1] * 7 + p[..., 0] * 5), *around(A, .6), .040, w, .4)
    f, bx = hand_of(A[2] + unit(*(A[2] - A[1])) * .25, (A[2] - A[1]) + (V(-.2, 1.2, -.1) if s > 0 else V(0, -.6, .4)), (.3 * s, .2, 1.) if s > 0 else (0, 1, .4), .95, .35, .72); a.bone(f"palm_{s}", f"arm1_{s}", A[2]); a.shape("bark", f, *bx, .026, f"palm_{s}", .4)
# ---- its wings: one raised and bare, one that has fallen over the heap ----------------------------------------------------------------------
gone = np.random.default_rng(5).random((3, 60)); wing(a, ["wing0_r", "wing1_r"], name, [o(-.30, 1.30, -.22), o(-1.0, 2.0, -.45), o(-1.95, 2.55, -.5), o(-2.9, 2.35, -.3)], "ash_d", "ash_b", "bark", 26, [2.4, 4.2, 5.0, 4.6], (0, 0, -1), (-.10, 1.0), .42, bare=lambda k, i: gone[k, i] < .42)
wing(a, ["wing0_l", "wing1_l"], name, [o(.30, 1.30, -.22), o(1.0, 1.72, -.40), o(1.85, 1.35, -.20), o(2.5, .45, .10)], "ash_b", "bone", "bark", 26, [2.2, 3.8, 4.4, 3.8], (0, 0, 1), (-.05, .85), .44, bare=lambda k, i: gone[k, i + 28] < .22)
# ---- the halo, cut from an old trunk, in pieces ----------------------------------------------------------------------------------------
HC = o(0, 2.15, -.42); a.bone("halo", name, HC); F = frame((.25, -.05, 1.))
for i, (t0, t1, out, tw) in enumerate(((-.9, .35, 0, 0), (.55, 1.35, .25, .1), (1.75, 2.35, .55, -.2), (3.1, 4.0, .1, .1), (4.35, 5.05, .30, -.1))):
    T = np.linspace(t0, t1, max(5, int((t1 - t0) * 14))); mid = (t0 + t1) / 2; b = f"piece{i}"; q = lambda t, r, z=0.: HC + F @ V(np.sin(t) * r + np.sin(mid) * out, np.cos(t) * r + np.cos(mid) * out, z + tw * np.sin(t - mid)); a.bone(b, "halo", q(mid, 2.4)); m = a.faces(b)
    m.tube("bark", [q(t, 2.75) for t in T], .17, 7); [m.tube(c, [q(t, r, .02) for t in T], w, 6) for c, r, w in (("ring_a", 2.48, .13), ("ring_b", 2.27, .10), ("ring_a", 2.10, .075))]
    for t in T[1:-1:3]: crystal(m, ("bark", "bark"), [q(t, 2.85), q(t, 2.95), q(t + .05 * np.sin(t * 9), 3.25 + .35 * (1 + np.sin(t * 7)))], [.03, .10, 0], 4)
# ---- threads and thin limbs, on its right side only --------------------------------------------------------------------------------------
for i in range(30):
    y0 = rng.uniform(1.0, 4.6); z0 = rng.uniform(-1.5, 3.2); P = [V(-rng.uniform(3.5, 6.0), y0 * .8, z0)]; d = unit(-1, rng.uniform(-.1, .9), rng.normal(0, .35)); b = f"th{i}"; a.bone(b, "heap", P[0]); m = a.faces(b); thick = i % 3 == 0; N = 9 if thick else 15
    for j in range(N): d = unit(*(d + V(-.05, -.16 if thick else -.09, 0) + rng.normal(0, .42 if thick else .30, 3))); P.append(P[-1] + d * rng.uniform(.6, 1.1) * (1.0 if thick else .75)); P[-1][1] = max(P[-1][1], .06)
    S = [along(P, t)[0] for t in np.linspace(0, 1, 34)]; m.tube("bark" if thick else ("ash_b", "ash_d")[i % 2], S, np.linspace(.17 if thick else .050, .02 if thick else .018, 34), 6 if thick else 3)
    if thick: [m.tube("bark", [S[-1], S[-1] + unit(*(d + rng.normal(0, .6, 3))) * .55], [.03, .004], 4) for _ in range(4)]
    elif i % 2: m.tube("ink", [S[20], S[20] - V(0, min(S[20][1] - .02, rng.uniform(.8, 2.5)), 0)], [.012, .02], 3)
# ---- what has run out of them ------------------------------------------------------------------------------------------------------------
m = a.faces("root")
for x, z, r in ((0, 5.2, 3.6), (-6, 3.8, 3.0), (6.2, 3.6, 2.6), (-9.5, 1.5, 2.2), (2.8, 7.4, 1.0), (-3.6, 8.0, .8)):
    T = np.linspace(2 * np.pi, 0, 48, False); s = rng.uniform(0, 6); R = [r * (1 + .16 * np.sin(t * 3 + s) + .10 * np.sin(t * 7 + s * 2) + .06 * np.sin(t * 13 + s)) for t in T]
    for i in range(48): m.face("ink", V(x, .03, z), V(x + R[i] * np.sin(T[i]), .03, z + .6 * R[i] * np.cos(T[i])), V(x + R[(i + 1) % 48] * np.sin(T[(i + 1) % 48]), .03, z + .6 * R[(i + 1) % 48] * np.cos(T[(i + 1) % 48])), out=(0, 1, 0))
print("figures", n_, "largest", BIG); a.write()

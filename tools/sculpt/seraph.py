"""Sculpts what grows out of the Archmage in her second form. She put her own words into the mouth of a child that never spoke, until everybody knelt. Now everything she said it saw looks back at her.
Seraphim are burning serpents with six wings: below the waist she is a serpent, her wings are rows of pages with eyes in them, two hands of gold do the pointing for her, and the child's crown of twelve lights hangs over her head.
Her own body is showcase/con_archmage_*.glb. In metres, about nine high, with the ground at 0. Writes godot/showcase/seraph.glb. Usage: python tools/sculpt/seraph.py
"""
from finals import *

a = Aspect("seraph"); a.bone("root", None, (0, 0, 0)); a.bone("hips", "root", (0, 4.3, 0)); a.bone("breast", "hips", (0, 5.1, -.1)); a.bone("crown", "breast", (0, 8.3, 0))
# ---- the serpent, from her waist down into its coils ---------------------------------------------------------------------------------
P = [(0, 4.75, -.02), (0, 3.9, .02), (.05, 2.9, .30), (.10, 1.75, .25), (.0, .85, -.75), (-1.55, .55, -1.45), (-2.75, .50, -.10), (-1.75, .48, 1.55), (.35, .46, 1.90), (2.35, .44, 1.05), (3.15, .40, -.95), (2.35, .36, -2.75), (.65, .30, -3.35), (-1.10, .24, -3.75), (-2.6, .30, -4.35), (-3.6, .75, -4.75)]
N = 10; Q = [along(P, t) for t in np.linspace(0, 1, 90)]; QP = np.array([q[0] for q in Q]); RAD = lambda t: np.interp(t, [0, .06, .14, .25, .6, .85, 1], [.30, .46, .56, .62, .46, .26, .03])
fl = a.limb([f"s{i}" for i in range(N)], "hips", [at(along(P, t)[0]) for t in np.linspace(0, 1, N + 1)])
FR = []                                               # along it: the side, what is its back, and the way it goes
for p, d in Q:
    b = V(0, 0, -1) if abs(d[1]) > .8 else V(0, 1, 0); k = ss(.35, .9, abs(d[1])); b = unit(*(V(0, 1, 0) * (1 - k) + V(0, 0, -1) * k)); b = unit(*(b - d * (b @ d))); FR.append((np.cross(d, b), b, d))
def way(p):
    d = np.full(p.shape[:-1], 1e9, np.float32); t = np.zeros_like(d); an = np.zeros_like(d)
    for i, (b, c) in enumerate(zip(QP, QP[1:])):
        l = c - b; k = np.clip((p - b) @ l / (l @ l), 0, 1); r = p - b - k[..., None] * l; e = (r * r).sum(-1); m = e < d; d = np.where(m, e, d); t = np.where(m, (i + k) / (len(QP) - 1), t); an = np.where(m, np.arctan2(r @ FR[i][0], r @ FR[i][1]), an)
    return np.sqrt(d), t, an
LEN = float(np.linalg.norm(np.diff(QP, axis=0), axis=1).sum())
def snake(p): d, t, an = way(p); return d - RAD(t).astype(np.float32), t, an
def scaled(p):
    d, t, an = snake(p); back = ss(2.2, 1.9, np.abs(an)); u = t * LEN / .34; v = an / .42; e = np.abs((u + .5 * (np.floor(v + .5) % 2)) % 1 - .15) ; return d - .030 * back * ((u + .5 * (np.floor(v + .5) % 2)) % 1) * np.cos((v + .5) % 1 * np.pi - np.pi / 2), t, an, back
B = ((-4.2, -.05, -5.3), (4.0, 5.0, 2.7))
a.shape("scale", lambda p: (lambda r: np.maximum(r[0], np.abs(r[2]) - 2.12))(scaled(p)), *B, .036, fl, .40); a.shape("belly", lambda p: (lambda r: np.maximum(r[0] - .012 - .022 * np.abs(np.sin(r[1] * LEN * np.pi / .30)), 2.08 - np.abs(r[2])))(snake(p)), *B, .036, fl, .40)
a.shape("gold", lambda p: (lambda r: np.maximum(np.abs(r[0] - .02) - .035, np.abs(np.abs(r[2]) - 2.10) * .5 - .030))(snake(p)), *B, .034, fl, .35)
m = a.faces(fl)
for i, t in enumerate(np.linspace(.12, .97, 40)):     # a crest of pages down its back
    p, d = along(P, t); j = min(int(t * 89), 88); s_, b, _ = FR[j]; r = float(RAD(t)); l = .62 * np.interp(t, [0, .3, 1], [.8, 1., 1.3]); blade(m, "page" if i % 2 else "lilac", p + b * r * .92, b * .8 + d * .95, s_, l, .13, .02, 4, "gold", "gold" if i % 2 else None)
for i in range(7): t = 1.; p, d = along(P, 1.); an = i * 2 * np.pi / 7; s_, b, _ = FR[88]; blade(m, "page" if i % 2 else "feather", p - d * .1, d * 1.2 + (s_ * np.sin(an) + b * np.cos(an)) * .7, s_ * np.sin(an) + b * np.cos(an), 1.45, .24, .15, 6, "gold", "gold")
def eye(n, up, c, d, r, lash=True, up_=(0, 1, 0)):
    """An eye that looks along d, with a lid of gold and lashes like rays."""
    M = frame(d, up_); C = V(*c); a.bone(n, up, C); m = a.faces(n); o = lambda x, y, z: C + M @ V(x, y, z) * r; orb(m, "white", C, r, 14)
    T = np.linspace(0, 2 * np.pi, 21)[:-1]; ball_ = lambda q, k: [o(q * np.sin(t), q * np.cos(t), np.sqrt(max(0, 1 - q * q)) + k) for t in T]; m.face("iris", *ball_(.56, .10), out=d); m.face("lamp", *[o(.15 * np.sin(t), .44 * np.cos(t), .97) for t in T], out=d)
    for q in (.60,): m.tube("gold", ball_(q, .05) + ball_(q, .05)[:1], r * .06, 4)
    al = lambda s: [o(1.42 * np.cos(t), s * 1.02 * np.sin(t) ** 1.2, .42 + .28 * np.sin(t)) for t in np.linspace(0, np.pi, 11)]
    for s in (1, -1): m.tube("gold", al(s), r * np.interp(np.linspace(0, 1, 11), [0, .5, 1], [.04, .15, .04]), 5)
    if lash:
        for t in np.linspace(.5, np.pi - .5, 5): b = o(1.42 * np.cos(t), 1.02 * np.sin(t), .60); e = unit(*(M @ V(np.cos(t), np.sin(t), .1))); crystal(m, ("gold", "gold"), [b, b + e * r * .55], [r * .10, 0], 4)
for i, t in enumerate((.155, .205, .42, .50, .575, .66)): p, d = along(P, t); j = int(t * 89); s_, b, _ = FR[j]; q = unit(*(-b)) if i < 2 else unit(*(s_ * -1 + b * .55)); eye(f"se{i}", f"s{min(int(t * N + .5), N - 1)}", p + q * RAD(t) * .84, q, .25 if i < 2 else .22, False)
# ---- a ruff of feathers where she ends and the serpent begins ------------------------------------------------------------------------------
m = a.faces("hips")
for k, (y, r0, l, w, n_, part, tip) in enumerate(((4.62, .34, 1.75, .30, 12, "feather", "gold"), (4.74, .32, 1.25, .26, 11, "page", "gold"), (4.84, .30, .70, .20, 11, "lilac", None))):
    for i in range(n_): t = (i + .5 * (k % 2)) * 2 * np.pi / n_; u = V(np.sin(t), 0, np.cos(t)); blade(m, part, u * r0 + V(0, y, 0), u * (.42 + .10 * k) + V(0, -1, 0), u, l * (1 + .12 * np.cos(i * 2.3)), w, .10, 6, "gold", tip)
# ---- six wings ----------------------------------------------------------------------------------------------------------------------------------
mir = lambda s, c: V(c[0] * s, c[1], c[2])
def wing(k, s, q, W, count, lengths, spread, w, eyes):
    W = [mir(s, c) for c in W]; names = [f"w{k}0_{q}", f"w{k}1_{q}"]; fw = a.limb(names, "breast", [W[0], W[len(W) // 2], W[-1]]); n = V(0, 0, s); m = a.faces(fw); m.tube("feather", [along(W, t)[0] for t in np.linspace(0, 1, 16)], np.linspace(.21, .05, 16), 8); m.tube("gold", [along(W, t)[0] + V(0, .13, .10) for t in np.linspace(0, 1, 16)], np.linspace(.07, .02, 16), 5)
    for r_, (rl, rw, lift, part, tip) in enumerate(((1., 1., 0., "feather", "page"), (.66, .95, .06, "page", "gold"), (.38, .9, .12, "lilac", None))):
        n_ = int(count * (1 - .12 * r_))
        for i in range(n_):
            t = (i + .5) / n_; p, d = along(W, t); l = np.interp(t, np.linspace(0, 1, len(lengths)), lengths) * rl * (1 + .06 * np.sin(i * 2.7)); g = np.interp(t, [0, 1], spread); x = unit(*np.cross(d, n)); nn = V(0, 0, 1.); e = unit(*(x * np.cos(g) + d * np.sin(g))); blade(m, part, p + nn * lift - e * .06, e, nn, l, w * rw * (.7 + .12 * l), .10, 6, "gold" if r_ < 2 else None, tip)
    for j, (t, r) in enumerate(eyes): p, d = along(W, t); x = unit(*np.cross(d, n)); eye(f"we{k}{j}_{q}", names[0 if t < .5 else 1], p + x * (.30 + r * 1.3) + V(0, 0, .22), (s * .12, 0, 1), r)
for s, q in ((1, "l"), (-1, "r")):
    wing(0, s, q, ((.22, 6.10, -.42), (1.35, 7.75, -.95), (3.1, 9.15, -1.10), (5.1, 9.45, -.95), (6.5, 8.75, -.70)), 24, [1.2, 2.3, 3.1, 3.5, 3.1], (-.15, 1.05), .27, ((.24, .22), (.46, .30), (.68, .25), (.86, .18)))
    wing(1, s, q, ((.24, 5.70, -.45), (1.55, 6.05, -1.05), (3.35, 5.95, -1.30), (5.0, 5.05, -1.15)), 18, [1.0, 1.8, 2.3, 2.1], (.0, 1.0), .24, ((.42, .24), (.72, .19)))
    wing(2, s, q, ((.20, 5.30, -.42), (1.10, 4.95, -.95), (2.35, 4.05, -1.05), (3.2, 2.75, -.80)), 14, [.8, 1.4, 1.8, 1.7], (.1, .9), .22, ((.55, .18),))
    # ---- two hands that point for her
    A = [mir(s, c) for c in ((.42, 5.75, -.40), (2.10, 5.35, .15), (2.30, 4.05, 1.85))]; w = a.limb([f"arm0_{q}", f"arm1_{q}"], "breast", A); a.shape("skin", lambda p, A=A: smin(rope(p, [at(c) for c in A], [.13, .17, .13], .03, 8), L(p - A[1]) - .20, .08) - .012 * np.sin(p[..., 1] * 30), *around(A, .4), .026, w, .4); m = a.faces(w)
    for t_ in (.30, .45, .62, .90): p, d = along(A, t_); m.tube("gold", [p - d * .05, p + d * .05], .235, 12)
    f, bx = hand_of(A[2] + mir(s, (0, -.10, .22)), mir(s, (-.20, -.22, 1.)), mir(s, (.35, 1., .2)), .88, .62, .55); a.bone(f"hand_{q}", f"arm1_{q}", A[2]); a.shape("skin", f, *bx, .022, f"hand_{q}", .4); m = a.faces(f"hand_{q}"); W0 = A[2] + mir(s, (0, -.10, .22)); M = frame(mir(s, (-.20, -.22, 1.)), mir(s, (.35, 1., .2)))
    for x, y, z in ((-.48, -.28, 1.62), (-.165, -.28, 1.62), (.18, -.28, 1.62), (.495, -.28, 1.62), (-.77, -.24, .92)): b = W0 + M @ V(x, y, z) * .88; crystal(m, ("gold", "gold"), [b - M @ V(0, 0, .12), b + M @ V(0, -.18, .18), b + M @ V(0, -.62, .34)], [.10, .085, 0], 5)
    m.tube("gold", [W0 + M @ V(np.sin(t) * .27, np.cos(t) * .20, .02) for t in np.linspace(0, 2 * np.pi, 17)], .055, 6)
# ---- two wheels with eyes in their rims, behind her ---------------------------------------------------------------------------------------------------
C = V(0, 7.15, -1.35)
for n, R, tilt_a, cnt in (("wheel0", 2.05, .30, 6), ("wheel1", 1.62, -.85, 5)):
    a.bone(n, "breast", C); m = a.faces(n); M = frame((np.sin(tilt_a), .22, np.cos(tilt_a))); pt = lambda t, r, z=0.: C + M @ V(np.sin(t) * r, np.cos(t) * r, z); T = np.linspace(0, 2 * np.pi, 61); m.tube("gold", [pt(t, R) for t in T], .085, 7); m.tube("gold", [pt(t, R + .27) for t in T], .035, 5); m.tube("lamp", [pt(t, R + .15) for t in T], .022, 4)
    for k in range(cnt * 4): t = k * 2 * np.pi / cnt / 4; m.tube("gold", [pt(t, R), pt(t, R + .27)], .022, 4); crystal(m, ("gold", "gold"), [pt(t, R + .27), pt(t, R + (.62 if k % 4 == 2 else .42))], [.05, 0], 4)
    for k in range(cnt): eye(f"{n}e{k}", n, pt(k * 2 * np.pi / cnt, R + .10, .06), M[:, 2], .20, False)
# ---- the child's crown: twelve lights, too large for her ------------------------------------------------------------------------------------------------
C = V(0, 9.05, -.10); m = a.faces("crown"); T = np.linspace(0, 2 * np.pi, 49); ptc = lambda t, r, y=0.: C + V(np.sin(t) * r, y, np.cos(t) * r); m.tube("gold", [ptc(t, .95) for t in T], .045, 6); m.tube("gold", [ptc(t, .95, .17) for t in T], .022, 5)
for k in range(12):
    t = k * np.pi / 6; h = .62 if k % 3 == 0 else .40; m.tube("gold", [ptc(t, .95), ptc(t, 1.0, h)], [.045, .02], 5); o_ = ptc(t, 1.0, h + .16); s_ = V(np.cos(t), 0, -np.sin(t)); u = V(np.sin(t), 0, np.cos(t))
    for e, l in ((V(0, 1, 0), .24), (V(0, -1, 0), .20), (s_, .15), (-s_, .15), (u, .10), (-u, .10)): crystal(m, ("lamp", "lamp"), [o_, o_ + e * l], [.055, 0], 4)
a.write()

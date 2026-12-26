"""Sculpts Ocaso, the end that you have called: a whale as black as the sky with no stars left, which has already swallowed them: they still shine a little through its skin.
It comes up through the floor as if the world were water, to fetch what is left; you too. In its eye stands an eclipse. When it opens, its throat unfolds and the last sun hangs in it.
In units of ten metres, with the ground at 0. Writes godot/showcase/ocaso.glb. Usage: python tools/sculpt/ocaso.py
"""
from aspect import *

a = Aspect("ocaso"); a.bone("root", None, (0, 0, 0)); rng = np.random.default_rng(9)
SP = [(0, -1.2, -3.6), (0, 1.8, -3.9), (0, 4.9, -3.3), (0, 7.4, -1.7), (0, 8.7, .6)]; flow = a.limb(["body0", "body1", "body2", "head"], "root", SP)
HD = unit(0, -.05, 1.); HP = V(0, 8.55, .3)                                  # the head looks ahead; its jaw hangs below
tr = lambda p: rope(p, SP[:4] + [(0, 8.5, .2)], [2.0, 2.15, 2.10, 1.85, 1.55], .1, 12)
upper = lambda p: smin(tr(p), smax(ell(p, HP + V(0, .05, 1.55), (1.62, 1.02, 3.35)), HP[1] - .42 - .22 * np.clip(p[..., 2] - .5, 0, 9) ** .9 * .6 - p[..., 1] - 9. * (p[..., 2] < .2), .12), .35)
TH = [(0, 3.2, -1.95), (0, 5.3, -1.0), (0, 7.0, .8)]
B = ((-2.9, 0, -6.3), (2.9, 10.2, 5.6))
hide = lambda p: upper(p) + .012 * np.sin(p[..., 1] * 9 + p[..., 0] * 7) * np.sin(p[..., 2] * 8)
a.shape("black", lambda p: np.maximum(hide(p), .0 - p[..., 1]), *B, .060, flow, .35)
# ---- the jaw, a great pleated bag ---------------------------------------------------------------------------------------------
JH = V(0, 7.55, -.2); a.bone("jaw", "head", JH)
def bag(p): d = smin(ell(p, (0, 7.35, 1.75), (1.62, 1.30, 3.15)), cap(p, (0, 6.6, .3), (0, 4.0, -1.75), 1.45, 1.30), .7); return smax(d, p[..., 1] - (7.72 + .13 * np.clip(p[..., 2] - .5, 0, 9)) , .10)
pl = lambda p: every_(np.arctan2(p[..., 0], 8.7 - p[..., 1] + .5 * np.minimum(p[..., 2], 0)) + .012 * np.sin(p[..., 2] * 2 + p[..., 1]), np.pi / 17)
jw = lambda v: (lambda k: {"jaw": k, "head": (1 - k) * .4, "body2": (1 - k) * .6})(ss(-2.6, 1.4, v[:, 2] + .25 * (v[:, 1] - 6)))
JB = ((-2.0, 2.2, -3.6), (2.0, 8.8, 5.2))
throat = lambda p: bag(p) - .10 * np.clip(np.abs(pl(p)) * 17 / np.pi * 2, 0, 1) ** .5
a.shape("ash", throat, *JB, .046, jw, .4)
a.shape("ember", paint(bag, lambda p: np.maximum((np.abs(pl(p)) - .020) * 1.5, p[..., 1] - 7.45), .075), *JB, .040, jw, .35)
a.shape("gum", lambda p: np.maximum(np.abs(bag(p) + .05) - .10, np.abs(p[..., 1] - (7.72 + .13 * np.clip(p[..., 2] - .5, 0, 9))) - .10) + 9 * (p[..., 2] < .3), *JB, .034, "jaw", .4)
# teeth like the bars of a gate: thin, white, many
mu, ml = a.faces("head"), a.faces("jaw")
for i, t in enumerate(np.linspace(-1.33, 1.33, 25)):
    z = 1.40 + 2.95 * np.cos(t); x = 1.40 * np.sin(t); l = 1.15 + .35 * ((i * 5) % 4) / 3; y = 8.35 + .06 * np.clip(z, 0, 9); crystal(mu, ("tooth", "tooth_b"), [V(x, y, z), V(x * 1.01, y - l * .5, z + .05), V(x * .97, y - l, z - .05)], [.085, .065, 0], 5)
    if i % 2 == 0: y = 7.75 + .10 * np.clip(z, 0, 9); crystal(ml, ("tooth", "tooth_b"), [V(x * .93, y - .1, z - .12), V(x * .93, y + .55, z - .10)], [.080, 0], 5)
# ---- the sun that it has swallowed ----------------------------------------------------------------------------------------------
SC = V(0, 7.55, 1.2); a.bone("sun", "head", SC); m = a.faces("sun"); orb(m, "core", SC, .62, 20)
for r, w_ in ((.86, .035), (1.05, .018)): m.tube("corona", [SC + r * V(np.sin(t), np.cos(t), 0) for t in np.linspace(0, 2 * np.pi, 49)], w_, 5)
for k in range(24): t = k * np.pi / 12; d = V(np.sin(t), np.cos(t), .1); m.tube("corona", [SC + d * .70, SC + d * (1.35 if k % 3 == 0 else 1.0)], [.040, .002], 4)
# ---- eyes: an eclipse on each side ------------------------------------------------------------------------------------------------
z0, y0 = .95, 8.55; x0 = next(x for x in np.linspace(2.6, 0, 600) if hide(V(x, y0, z0)[None])[0] < 0); g = V(*[(hide((V(x0, y0, z0) + e)[None]) - hide((V(x0, y0, z0) - e)[None]))[0] for e in np.eye(3) * .05]); n = unit(*(unit(*g) + V(0, -.05, .45))); s_ = unit(*np.cross(V(0, 1, 0), n)); u_ = np.cross(n, s_); E = V(x0, y0, z0) - unit(*g) * .30
for q, f in (("l", at), ("r", flip)): a.bone("eye_" + q, "head", f(E))
m = a.faces("eye_", True); a.shape("black", lambda p: L(p - E) - .46, E - .7, E + .7, .03, "eye_", .4, True); EE = E + n * .43
m.tube("corona", [EE + .30 * (s_ * np.sin(t) + u_ * np.cos(t)) for t in np.linspace(0, 2 * np.pi, 33)], .055, 6); m.face("void", *[EE + n * .05 + .27 * (s_ * np.sin(t) + u_ * np.cos(t)) for t in np.arange(24) * np.pi / 12], out=n)
for k in range(14): t = k * np.pi / 7 + .2; d = s_ * np.sin(t) + u_ * np.cos(t); m.tube("corona", [EE + d * .32, EE + d * (.62 if k % 2 == 0 else .46)], [.028, .002], 4)
# ---- fins as long as wings, torn at the hind edge ------------------------------------------------------------------------------------
FP = [V(1.6, 5.9, -1.5), V(3.7, 6.6, -.7), V(6.0, 6.0, .5), V(7.9, 3.9, 1.6), V(8.9, 1.6, 2.2)]; w = a.limbs(["fin0_", "fin1_", "fin2_"], "body2", [FP[0], FP[1], FP[3], FP[4]])
def fin(p):
    best = np.full(p.shape[:-1], 9., np.float32); 
    for k in range(4):
        A, C = FP[k], FP[k + 1]; d = C - A; t = np.clip(((p - A) @ d) / (d @ d), 0, 1); q = p - A - t[..., None] * d; b = unit(*np.cross(d, V(0, .25, 1.))); c = unit(*np.cross(b, d)); wd = np.interp(k + t, [0, .8, 2, 3, 4], [1.0, 1.15, 1.05, .75, .10]); u = q @ c; v = q @ b; along = q @ unit(*d); wd = wd * (1 + .16 * np.abs(np.sin((k + t) * 5.5)) * (u < 0))
        best = np.minimum(best, (np.sqrt((u / wd) ** 2 + (v / (.26 * wd + .03)) ** 2 + (along / (wd * .7 + .02)) ** 2) - 1) * (.24 * wd + .02))
    return best
a.shape("black", fin, *around(FP, 1.5), .050, w, .35, True)
lead = [p + unit(*np.cross(unit(*np.cross(FP[min(i + 1, 4)] - FP[max(i - 1, 0)], V(0, .25, 1.))), FP[min(i + 1, 4)] - FP[max(i - 1, 0)])) * ww for i, (p, ww) in enumerate(zip(FP, [.9, 1.0, .95, .66, .12]))]
m = a.faces(w, True)
for i in range(1, 9): k = i / 9 * 3.6 + .3; j = min(int(k), 3); p = lead[j] + (lead[j + 1] - lead[j]) * (k - j); d = unit(*(lead[j + 1] - lead[j])); o = unit(*(p - (FP[j] + (FP[j + 1] - FP[j]) * (k - j)))); crystal(m, ("tooth", "tooth_b"), [p - o * .15, p + o * .12, p + o * .42 + d * .12], [.12, .10, 0], 5)
# ---- along its back, the last splinters of the sky; at its foot the floor breaks like water -------------------------------------------------
for i in range(9):
    k = .7 + i * .28; j = int(k); A, C = V(*SP[j]), V(*SP[j + 1]); c = A + (C - A) * (k - j); d = unit(*(C - A)); b = unit(*np.cross(V(1, 0, 0), d)) * 1.; b = b if b[2] < 0 or b[1] > 0 else -b; r = 1.95; h = .9 + .9 * np.sin(i * .38); crystal(a.faces(flow), ("fin", "black"), [c + b * (r - .3), c + b * (r + h * .45) - d * h * .25, c + b * (r + h) - d * h * .8], [.36, .22, 0], 4, .78)
m = a.faces("root"); PC = V(0, .06, -3.4)
for r, w_, part in ((2.75, .10, "corona"), (3.5, .05, "corona"), (4.5, .03, "corona")): m.tube(part, [PC + r * (1 + .03 * np.sin(5 * t)) * V(np.sin(t), 0, np.cos(t)) for t in np.linspace(0, 2 * np.pi, 65)], w_, 4)
m.face("void", *[PC + 4.9 * (1 + .04 * np.sin(7 * t)) * V(np.sin(t), 0, np.cos(t)) - V(0, .03, 0) for t in np.arange(64) * np.pi / 32], out=(0, 1, 0))
for i in range(15): t = i * 2 * np.pi / 15 + .1; r = 2.9 + .5 * (i % 3); d = V(np.sin(t), 0, np.cos(t)); b = PC + d * r; h = 1.0 + .7 * ((i * 7) % 5) / 4; crystal(m, ("slab", "slab_b"), [b - V(0, .3, 0), b + V(0, h * .6, 0) + d * h * .35, b + V(0, h, 0) + d * h * .75], [.48, .34, .0], 4, i)
m = a.faces(flow); n_ = 0
while n_ < 170:                                      # the stars that it has swallowed
    k = rng.uniform(.6, 4); j = min(int(k), 3); c = V(*SP[j]) + (V(*SP[j + 1]) - V(*SP[j])) * (k - j) + V(0, 0, 3.2 * max(0, k - 3)); d = unit(*rng.normal(size=3)); q = next((c + d * r for r in np.linspace(1.0, 4, 200) if hide((c + d * r)[None])[0] > 0), None)
    if q is None or bag(q[None])[0] < .15 or q[1] < .4: continue
    orb(m, "star", q, .018 + .040 * rng.random() ** 3, 5); n_ += 1
a.write()

"""Sculpts Vigilia, the aspect of the Crown (Keter: the origin, what cannot be known): what lay under the sheet in the grey temple, and the temple's own mourning, standing up.
Nobody sees what is beneath. It has no face, only the empty ring of light; the towers of the old world push the cloth up from inside like bones, and street lamps burn on its shoulders for candles. Its crown never touched it. When it opens, the sheet parts at the breast, and there is no body, only a night with the whole Tree in it: the only colours in the city.
In units of twelve metres, with the ground at 0. Writes godot/showcase/vigilia.glb. Usage: python tools/sculpt/vigilia.py
"""
from aspect import *

a = Aspect("vigilia"); a.bone("root", None, (0, 0, 0)); a.bone("body", "root", (0, 2.2, -.8)); a.bone("chest", "body", (0, 3.9, -.5)); a.bone("neck", "chest", (0, 4.9, .3)); a.bone("head", "neck", (0, 6.1, 1.35)); rng = np.random.default_rng(21)
ARM = [(1.55, 4.45, -.10), (2.75, 3.05, 1.05), (2.30, 1.25, 2.75), (2.05, .55, 3.35)]; arm_w = a.limbs(["arm0_", "arm1_", "hand_"], "chest", ARM)
TW = [(-1.15, 6.55, -1.30, .34), (-.45, 5.75, -1.75, .30), (.85, 6.15, -1.55, .36), (1.70, 5.35, -1.10, .27), (-2.05, 5.05, -.95, .26), (.25, 4.9, -2.45, .30), (-1.25, 4.3, -2.65, .27), (1.45, 4.05, -2.5, .30)]      # towers under the cloth: x, height, z, half width
square = lambda p, x, z, w, top: most(np.abs(p[..., 0] - x) - w, np.abs(p[..., 2] - z) - w, p[..., 1] - top)
def form(p):                                         # what the cloth lies on
    x, y, z = p[..., 0], p[..., 1], p[..., 2]
    d = smin(ell(p, (0, 4.15, -.45), (1.95, 1.15, 1.25)), cap(p, (0, 4.6, .0), (0, 6.15, 1.35), .85, .58), .5); d = smin(d, ell(p, (0, 6.42, 1.60), (.74, .92, .80)), .30)
    r = np.hypot(x / 1.12, z + .9 + .10 * (4 - y)); an = np.arctan2(x, z + .9); lean = 1.55 + .27 * (4.2 - y) + .55 * ss(1.6, 0, y) ** 2; d = smin(d, np.maximum((r - lean) * .85, y - 4.3), .8)
    for t in TW: d = smin(d, cap(p, (t[0], 2.5, t[2]), (t[0], t[1] - .16, t[2]), t[3] * 1.25, t[3] * .80), .42)
    q = sx(p); d = smin(d, rope(q, ARM[:3], [.64, .52, .46], .15, 6), .45)
    for i, k in enumerate(np.linspace(.12, .92, 22)):                                                          # cloth that hangs from its arms
        c = V(*ARM[0]) * (1 - k * 2) + V(*ARM[1]) * k * 2 if k < .5 else V(*ARM[1]) * (2 - 2 * k) + V(*ARM[2]) * (2 * k - 1); d = smin(d, cap(q, at(c), (c[0] * .98, max(.30, c[1] - 1.75 - 1.1 * (1 - k) - .22 * np.sin(k * 23)), c[2] - .25), .34, .10), .10)
    return d
def folds(p):
    x, y, z = p[..., 0], p[..., 1], p[..., 2]; an = np.arctan2(x, z + .7); low = ss(5.2, .8, y); u = an * 15 + 1.1 * np.sin(y * 1.1 + an * 3) + .5 * np.sin(y * 2.3)
    return low * (.115 * (1 - np.abs(np.sin(u * .5))) + .05 * np.sin(an * 31 + y * .8)) + (1 - low) * .030 * np.sin(x * 7 + y * 5 + 2 * np.sin(z * 3)) + ss(1.5, 2.1, np.abs(x)) * .085 * (1 - np.abs(np.sin(z * 4.2 + np.abs(x) * 2.6 + .5 * np.sin(y * 2)))) + .045 * np.sin(y * 3.4 + np.abs(x) * 4.5 - z * 2) * ss(3.0, 4.2, y) * ss(6.2, 5.0, y)
FC = V(0, 6.38, 2.30); face_ = lambda p: ell(p, at(FC + V(0, -.02, .12)), (.56, .70, .66))
cloth0 = lambda p: form(p) + folds(p) * .9 - .02
front = lambda p: np.maximum(np.abs(p[..., 0] - .10 * np.sin(p[..., 1] * 2.1)) - .036, .2 - p[..., 2])           # the seam at its breast
bite = lambda p: least(*[most(L((p - V(t[0], t[1] - .10, t[2])) * V(1, .8, 1)) - t[3] * 1.55 - .10 * np.sin(p[..., 1] * 13 + p[..., 0] * 17)) for t in TW[:4]])
CD = unit(*(V(*ARM[2]) - V(*ARM[1]))); cuff = lambda p: ell(sx(p), at(V(*ARM[2]) + CD * .42), (.62, .62, .66))
sheet = lambda p: smax(smax(np.maximum(cloth0(p), -(cloth0(p) + .15)), -face_(p), .05), np.maximum(-bite(p), -cuff(p)), .03)
opening = lambda p: np.maximum(front(p), p[..., 1] - 4.7)
def skin(v):
    x, y, z = v[:, 0], v[:, 1], v[:, 2]; up = ss(2.2, 3.9, y); W = {"body": 1 - up, "chest": up}; n = ss(4.6, 5.5, y) * ss(-.9, .2, z); h = ss(5.6, 6.3, y) * ss(-.6, .4, z)
    W = {"body": W["body"], "chest": W["chest"] * (1 - n), "neck": n * (1 - h), "head": n * h}
    q = np.abs(v * V(1, 1, 1)); q[:, 2] = z; P = [V(*c) for c in ARM[:3]]; dist = np.full(len(v), 9.); u = np.zeros(len(v))
    for i in range(2): d_ = P[i + 1] - P[i]; t = np.clip(((q - P[i]) * V(1, .35, 1)) @ d_ / ((d_ * V(1, .35, 1)) @ d_), 0, 1); c = P[i] + t[:, None] * d_; e = np.hypot(q[:, 0] - c[:, 0], q[:, 2] - c[:, 2]) + .5 * np.maximum(y - c[:, 1] - .3, 0); m = e < dist; dist[m] = e[m]; u[m] = i + t[m]
    k = ss(1.35, .55, dist) * ss(.25, .8, u) * ss(1.2, 1.9, q[:, 0]) * ss(0, .5, y); f = ss(.7, 1.3, u); cur = ss(1.55, .2, np.abs(x)) * ss(.0, .8, z) * ss(4.9, 4.2, y) * (1 - k)
    out = {n_: w * (1 - k) * (1 - cur) for n_, w in W.items()}
    mid = .10 * np.sin(y * 2.1)
    for s, side in (("l", x > mid), ("r", x <= mid)): out["arm0_" + s] = k * (1 - f) * side; out["arm1_" + s] = k * f * side; out["flap_" + s] = cur * side
    return out
for s, m_ in (("l", 1), ("r", -1)): a.bone("flap_" + s, "chest", (m_ * 1.55, 3.2, .6))
CB = ((-4.2, -.05, -4.6), (4.2, 7.7, 3.7))
a.shape("cloth", lambda p: most(sheet(p), -opening(p), -p[..., 1]), *CB, .046, skin, .5)
a.shape("hem", lambda p: most(np.abs(cloth0(p) + .02) - .05, np.abs(np.abs(p[..., 0] - .10 * np.sin(p[..., 1] * 2.1)) - .075) - .035, .3 - p[..., 2], p[..., 1] - 4.72), (-.5, 0, .3), (.5, 4.8, 3.2), .024, skin, .35)
a.shape("cloth", lambda p: (lambda x, y, z, an: np.maximum(np.hypot(x / 1.05, (z + 1.6) / 1.25) - 3.55 - .30 * np.sin(an * 7 + 1) - .14 * np.sin(an * 17), np.abs(y - .10 - .09 * np.sin(an * 21 + 2 * np.sin(np.hypot(x, z) * 1.5)) * ss(1.5, 3.2, np.hypot(x, z + 1.6))) - .055) * .6)(p[..., 0], p[..., 1], p[..., 2], np.arctan2(p[..., 0], p[..., 2] + 1.6)), (-4.4, -.1, -6.9), (4.4, .4, 3.6), .050, "root", .3)
# ---- no face: a hollow, and the empty ring of light ------------------------------------------------------------------------------------------
a.shape("void", lambda p: np.maximum(np.abs(face_(p) + .05) - .025, form(p) - .06), FC - 1.0, FC + V(1.0, 1.0, .9), .030, "head")
a.bone("ring", "head", FC + V(0, 0, .02)); m = a.faces("ring"); RC = FC + V(0, 0, .02)
m.tube("light", [RC + V(.40 * np.sin(t), .50 * np.cos(t), 0) for t in np.linspace(0, 2 * np.pi, 49)], .036, 6); m.tube("light", [RC + V(.29 * np.sin(t), .37 * np.cos(t), -.10) for t in np.linspace(.4, 2 * np.pi - .1, 39)], .010, 4)
for k in range(5): c = RC + V((k - 2) * .13, -.50 - .06 * abs(k - 2) * -1, .04); m.tube("light", [c, c - V(0, .55 + .5 * ((k * 3) % 5) / 5, 0)], [.012, .004], 4)           # it weeps light

# ---- the crown: broken, and hanging in the air ----------------------------------------------------------------------------------------------------------
CC = V(0, 7.85, 1.25); a.bone("crown", "head", CC)
for k in range(9):
    if k == 2: continue                              # one piece has been gone since the beginning
    t = k * 2 * np.pi / 9; n = f"crown{k}"; d = V(np.sin(t), 0, np.cos(t)); b = CC + d * .98; a.bone(n, "crown", b); m = a.faces(n); h = 1.35 if k % 2 == 0 else .92; w = .30
    with m.at(*b, turn=t):
        brick(m, "stone", -w, w, -.20, .16, -.09, .09, .035); brick(m, "stone_b", -w - .03, w + .03, -.26, -.17, -.12, .12, .03); brick(m, "stone_b", -w - .02, w + .02, .13, .20, -.11, .11, .025)
        m.pierced("stone", -w * .86, w * .86, .20, .72, [(0, .13, .26, .46, .15)], -.06, .06); crystal(m, ("stone", "stone_b"), [(0, .70, 0), (0, .92, 0), (0, .72 + h, 0)], [.20, .17, 0], 4, .78)
        for s in (-1, 1): crystal(m, ("stone", "stone_b"), [(s * w * .78, .66, 0), (s * w * .82, .80 + h * .42, 0)], [.085, 0], 4, .78)
        orb(m, "light", (0, .47, 0), .062, 8)
# ---- the towers where the cloth has torn, and the lamps -------------------------------------------------------------------------------------------------------
m = a.faces("chest")
for i, (x, top, z, w) in enumerate(TW[:4]):
    w = w * .92; y0 = top - 1.05; brick(m, "tower", x - w, x + w, y0, top + .05, z - w, z + w, .02); m.box("stone_b", x - w - .03, x + w + .03, top + .03, top + .09, z - w - .03, z + w + .03)
    for f in range(7):
        y = y0 + .10 + f * .145
        for j in range(4):
            u = (j - 1.5) * w * .46; lit = (f * 5 + j * 3 + i * 7) % 9 == 0; part = "candle" if lit else "pane"
            for s in (-1, 1): m.box(part, x + u - w * .15, x + u + w * .15, y, y + .085, z + s * w - .006, z + s * w + .006); m.box(part, x + s * w - .006, x + s * w + .006, y, y + .085, z + u - w * .15, z + u + w * .15)
    m.tube("iron", [(x + w * .4, top, z), (x + w * .4, top + .42, z)], .014, 4)
def ground_(x, z, hi): return next((y for y in np.linspace(hi, 1, 400) if cloth0(V(x, y, z)[None])[0] < 0), None)
for x, z, hi, h, bone, turn_a in ((1.15, .35, 6, .62, "chest", .5), (1.62, -.05, 6, .52, "chest", 1.2), (-1.25, .30, 6, .66, "chest", -.6), (-1.78, -.10, 6, .50, "chest", -1.1), (-.95, .62, 6, .44, "chest", -.2), (.72, .72, 6, .40, "chest", .2), (0, -.35, 7, .55, "chest", 0)):
    y = ground_(x, z, hi); m = a.faces(bone); d = V(np.sin(turn_a), 0, np.cos(turn_a)); b = V(x, y - .05, z); P = [b, b + V(0, h * .75, 0), b + V(0, h, 0) + d * .07, b + V(0, h * 1.02, 0) + d * .20]; m.tube("iron", P, [.026, .017, .015, .013], 5); orb(m, "candle", P[-1] - V(0, .055, 0), .058, 8); m.tube("iron", [P[-1] - V(0, .02, 0), P[-1] + V(0, .035, 0)], [.062, .02], 8)

# ---- hands with too many fingers, of the same stone as the mourners ---------------------------------------------------------------------------------------
H0 = V(*ARM[2]); HB = V(*ARM[3])
a.shape("hand", lambda p: smin(cap(p, at(H0 + V(.05, .15, -.35)), at(HB), .24, .19), ell(p, at(HB + V(0, -.05, .18)), (.40, .16, .36)), .12), *around([H0, HB], .75), .024, "hand_", .4, True)
for i in range(6):
    s = (i - 2.5) / 2.5; b = HB + V(s * .36, -.05, .36 - .12 * s * s); l = 1.0 - .22 * abs(s); d = V(s * .42, 0, 1.); P = [b, b + d * .55 * l + V(0, .26, 0), b + d * 1.15 * l + V(0, .02, 0), b + d * 1.55 * l + V(0, -.44, 0)]; w = a.limbs([f"f{i}a_", f"f{i}b_"], "hand_", [P[0], P[1], P[3]], True)
    a.shape("hand", lambda p, P=P: least(rope(p, [at(c) for c in P], [.095, .078, .060, .018], .03, 6), L(p - P[1]) - .098, L(p - (P[1] + P[2]) / 2 - V(0, .03, 0)) - .07), *around(P, .2), .018, w, .4, True)

# ---- inside: a night, and the Tree whole ---------------------------------------------------------------------------------------------------------------------------
a.shape("night", lambda p: smax(form(p) + .34, np.maximum(p[..., 1] - 4.75, np.maximum(-p[..., 1] + .05, np.abs(p[..., 0]) - 1.75)), .05), (-1.9, 0, -3.4), (1.9, 4.9, 2.8), .070, "body", .25)
m = a.faces("body")
for k in range(260):
    x, y = rng.uniform(-1.7, 1.7), rng.uniform(.2, 4.6); z = next((z for z in np.linspace(3, -.5, 160) if form(V(x, y, z)[None])[0] < -.34), None)
    if z is not None: orb(m, "star", (x, y, z), .010 + .028 * rng.random() ** 2.5, 5)
a.bone("tree", "chest", (0, 2.7, 1.55)); m = a.faces("tree"); TC = V(0, 2.55, 1.75); R = 1.95
P = [(0, 1.0), (.55, .72), (-.55, .72), (.55, .22), (-.55, .22), (0, 0), (.55, -.32), (-.55, -.32), (0, -.56), (0, -.98)]; q = [TC + V(x * R * .92, y * R, -.10 * abs(x)) for x, y in P]
for u, v in ((1, 2), (1, 3), (1, 6), (2, 3), (2, 4), (2, 6), (3, 5), (3, 6), (4, 5), (4, 6), (4, 7), (5, 6), (5, 8), (6, 7), (6, 8), (6, 9), (7, 8), (7, 9), (8, 9), (9, 10)): m.tube("web", [q[u - 1], q[v - 1]], .020, 4)
for i, c in enumerate(q): orb(m, f"s{i + 1}", c, .27 if i == 0 else .185, 14); m.tube(f"s{i + 1}", [c + V(.30 * np.sin(t), .30 * np.cos(t), 0) * (1.35 if i == 0 else 1) for t in np.linspace(0, 2 * np.pi, 25)], .014, 4)
a.write()

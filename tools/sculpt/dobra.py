"""Sculpts Dobra, the aspect of Understanding (Binah: structure and limitation): a long dragon of the classic kind that carries the city's current. It gives the raw power a shape: a line, a circuit, a limit.
Porcelain insulators stand along its back and copper is wound round it; lightning is its horns and its whiskers, and the pearl before its face is a ball of plasma. When it opens, its scales lift, and the current leaps from coil to coil.
In units of eight metres, with the ground at 0. Writes godot/showcase/dobra.glb. Usage: python tools/sculpt/dobra.py
"""
from aspect import *

a = Aspect("dobra"); a.bone("root", None, (0, 0, 0)); rng = np.random.default_rng(12)
WAY = [(5.6, 5.6, -4.6), (4.4, 4.1, -4.9), (2.6, 2.9, -4.5), (.2, 2.2, -4.2), (-2.4, 1.9, -3.4), (-3.9, 1.7, -1.4), (-3.1, 1.6, .7), (-.8, 1.55, 1.5), (1.7, 1.75, 1.3), (3.5, 2.7, .1), (3.4, 4.1, -1.5), (1.6, 5.0, -2.5), (-.7, 5.5, -2.5), (-2.3, 6.3, -1.6), (-2.1, 7.4, -.3), (-.9, 7.9, .75), (.1, 7.75, 1.7)]
LINE = np.array(smooth([at(c) for c in WAY], 24), np.float32); cum = np.concatenate([[0], np.cumsum(L(LINE[1:] - LINE[:-1]))]); LEN = cum[-1]
pos = lambda s: V(*[np.interp(s, cum, LINE[:, i]) for i in range(3)]); tan = lambda s: unit(*(pos(min(s + .12, LEN)) - pos(max(s - .12, 0))))
SS = np.linspace(0, LEN, 400); fr = []; up = V(0, 1, 0)
for s in SS:                                         # its back stays as high as the curve lets it
    t = tan(s); up = up - t * (up @ t); up = unit(*(up + .16 * (V(0, 1, 0) - t * t[1]))); fr.append(up)
fr = np.array(fr)
def frame(s): t = tan(s); u = V(*[np.interp(s, SS, fr[:, i]) for i in range(3)]); u = unit(*(u - t * (u @ t))); return pos(s), t, u, np.cross(u, t)      # point, forward, back, left
rad = lambda s: .78 * np.interp(s / LEN, [0, .10, .30, .62, .86, 1], [.13, .42, .88, 1.0, .86, .72])
NB = 26; names = [f"spine{i}" for i in range(NB)]; knots = [at(pos(LEN * (1 - i / NB))) for i in range(NB + 1)]; flow = a.limb(names, "root", knots)       # the chain hangs on the neck
def on(s, ang, out=0.): p, t, u, l = frame(s); r = rad(s) + out; return p + (u * np.cos(ang) + l * np.sin(ang)) * r       # ang 0 on the back
def bolt(m, part, p, q, n, amp, r, r1=None):         # a crooked line of light
    p, q = V(*p), V(*q); d = unit(*(q - p)); x = unit(*np.cross(d, V(.3, .9, .2))); y = np.cross(d, x); P = [p + (q - p) * i / n + (x * rng.uniform(.5, 1) * (-1) ** i + y * rng.uniform(-.7, .7)) * amp * (0 < i < n) for i in range(n + 1)]; m.tube(part, P, list(np.linspace(r, r1 if r1 is not None else r, n + 1)), 4); return P

# ---- the body: scales in rows, each over the next, plates under the belly ------------------------------------------------------------------------------
m = a.faces(flow); K = 9; s = .35; row = 0; WIDE = 2.05                                # scales go this far down each side
while s < LEN - .1:
    st = .30 * (.45 + .75 * rad(s) / .78)
    for j in range(-K, K + 1):
        h = .5 * (row % 2); ang = (j + h) * WIDE / K
        if abs(ang) > WIDE + .02: continue
        w = WIDE / K * .60; f = .055 * rad(s) / .78; root = min(s + st * .95, LEN); tip = max(s - st * .62, 0); mid = s + st * .10
        q = [on(root, ang - w * .8, .0), on(root, ang + w * .8, .0), on(mid, ang + w, f * .8), on(tip, ang, f * 1.7), on(mid, ang - w, f * .8)]; c = np.mean(q, 0); n = c - pos(s); k = (row * 3 + j * 5) % 7
        part = "gold" if row % 14 == 0 else ("scale_c" if abs(ang) > WIDE * .80 else ("scale_b" if k in (1, 4) else "scale")); m.face(part, *q, out=n)
        for x, y in ((2, 3), (3, 4)): g = (q[y] - q[x]) * .0; e = c - (c - q[x]) * .84, c - (c - q[y]) * .84; m.face("edge", q[x], q[y], e[1] + n * .02, e[0] + n * .02, out=n)
    a0 = WIDE - .10; T = np.linspace(a0, 2 * np.pi - a0, 7); nx = min(s + st * 1.5, LEN)
    for x, y in zip(T, T[1:]): q = [on(nx, x, -.01), on(nx, y, -.01), on(s, y, .05), on(s, x, .05)]; m.face("belly" if row % 2 else "belly_b", *q, out=np.mean(q, 0) - pos(s))
    s += st; row += 1
P = [pos(x) for x in np.linspace(.1, LEN, 130)]; m.tube("under", P, [rad(x) * .965 for x in np.linspace(.1, LEN, 130)], 12)
for sd in (-1, 1): m.tube("neon", [on(x, sd * (WIDE - .16), .075) for x in np.linspace(1.2, LEN - .3, 170)], .036, 4)                 # a line of light along each side
# crest: tongues of red fire, and between them the insulators
x = .9; i = 0; TOPS = []
while x < LEN - .9:
    p, t, u, l = frame(x); r = rad(x) / .78
    if i % 7 == 3 and x > 4:
        b = p + u * rad(x) * .95; m.tube("copper", [b - u * .05, b + u * .22 * r], .20 * r, 10)
        for k in range(4): c = b + u * (.26 + .17 * k) * r; m.tube("china", [c, c + u * .05 * r, c + u * .10 * r], [(.30 - .045 * k) * r, (.33 - .045 * k) * r, (.16 - .02 * k) * r], 12)
        c = b + u * 1.00 * r; m.tube("copper", [b + u * .8 * r, c], .06 * r, 6); orb(m, "spark", c + u * .06, .12 * r, 10); TOPS.append((x, c + u * .06))
    else:
        h = (.62 + .20 * np.sin(i * 1.9)) * r; b = p + u * rad(x) * .9
        for sd in (-1, 0, 1): d = unit(*(u - t * .75 + l * sd * .42)); hh = h * (1 if sd == 0 else .62); crystal(m, ("mane", "mane_b"), [b + l * sd * .12 * r, b + d * hh * .45 + t * .06, b + d * hh * 1.05 - t * hh * .30], [.15 * r, .13 * r, 0], 4, .78)
    x += .40 * (.5 + .5 * r); i += 1
# copper wound round it, in six places
for c in np.linspace(.16, .93, 7):
    c = c * LEN; n = 6; P = [on(c + (v / (2 * np.pi) - n / 2) * .13, v, .085) for v in np.linspace(0, 2 * np.pi * n, n * 18)]; m.tube("copper", P, .058, 5)
    for e in (-1, 1): z = c + e * (n / 2 * .13 + .07); m.tube("gold", [on(z, v, .07) for v in np.linspace(0, 2 * np.pi, 25)], .075, 5)
# tail: a fan of fins that ends in light
p, t, u, l = frame(.3)
for k in range(7): z = (k - 3) / 3; d = unit(*(-t + u * z * .85)); ln = 2.1 - .7 * abs(z); crystal(m, ("mane", "mane_b") if k % 2 else ("tuft", "tuft_b"), [p, p + d * ln * .5 + u * z * .1, p + d * ln - t * .25 + u * .25], [.13, .19, 0], 4, .78)

# ---- legs: strong arms, four claws, fire at the elbow --------------------------------------------------------------------------------------------------
def leg(nm, s0, sd, dirs, foot, look):
    p, t, u, l = frame(s0); A_ = p + l * sd * rad(s0) * .80 - u * .20; B_, C_ = A_ + V(*dirs[0]), A_ + V(*dirs[0]) + V(*dirs[1]); up_ = names[int(np.clip((1 - s0 / LEN) * NB, 0, NB - 1))]; w = a.limb([nm + "0", nm + "1", nm + "2"], up_, [at(A_), at(B_), at(C_), at(C_ + V(*look) * .5)]); f = unit(*look); o = V(*foot); r_ = unit(*np.cross(o, f)); o = np.cross(f, r_)
    arm = lambda q: smin(cap(q, at(A_), at(B_), .46, .25), cap(q, at(B_), at(C_), .27, .17), .12) - .030 * np.abs(np.sin(L(q - A_) * 13)) ; a.shape("scale", arm, *around([A_, B_, C_], .6), .030, w, .35)
    m = a.faces(w); m.tube("copper", [C_ + (B_ - C_) * .30, C_ + (B_ - C_) * .12], .235, 12); m.tube("gold", [C_ + (B_ - C_) * .12, C_ + (B_ - C_) * .06], .27, 12)
    toes = [(f * np.cos(g) + r_ * np.sin(g)) for g in (-.75, -.25, .25, .75)] + [-f * .8]
    a.shape("scale_b", lambda q: smin(ell(q, at(C_ + f * .10), (.26, .20, .26)), least(*[rope(q, [at(C_ + d * .1), at(C_ + d * .42 + o * .14), at(C_ + d * .72)], [.13, .115, .09], .03, 5) for d in toes]), .06), *around([C_], 1.05), .026, w, .4)
    for d in toes: b = C_ + d * .70; crystal(m, ("claw",), [b, b + d * .24 + o * .05, b + d * .42 - o * .26], [.095, .075, 0], 5)
    e = unit(*(B_ - (A_ + C_) / 2))
    for k in range(5): z = (k - 2) / 2; d = unit(*(e + u * z * .7)); crystal(m, ("mane", "mane_b"), [B_, B_ + d * .42, B_ + d * (.95 - .25 * abs(z)) + V(0, .22, 0)], [.12, .11, 0], 4, .78)
    return C_, f, o
leg("hind_l", LEN * .345, 1, ((-.7, .1, -.5), (.1, -1.35, .3)), (0, 1, 0), (-.4, 0, 1)); leg("hind_r", LEN * .41, -1, ((.5, .15, .75), (.5, -1.3, .2)), (0, 1, 0), (.2, 0, 1))
leg("fore_r", LEN * .80, -1, ((-.9, -.55, .5), (-.35, -.55, 1.15)), (.3, .6, .5), (-.2, -.45, .85)); PALM, PF, PO = leg("fore_l", LEN * .775, 1, ((1.0, -.5, .8), (.75, .45, 1.15)), (0, 1, 0), (.2, .1, 1))

# ---- the pearl: a ball of plasma over its open claw -------------------------------------------------------------------------------------------------------------
PC = PALM + V(.10, .95, .25); a.bone("pearl", "fore_l2", PC); m = a.faces("pearl"); orb(m, "plasma", PC, .30, 14)
for i in range(16): y = 1 - 2 * (i + .5) / 16; g = i * 2.39996; r = np.sqrt(1 - y * y); bolt(m, "arc", PC, PC + V(r * np.sin(g), y, r * np.cos(g)) * .78, 4, .09, .030, .010)
for g in (0., 1.05, 2.1): m.tube("copper", [PC + (V(np.cos(g), 0, np.sin(g)) * np.cos(v) + V(0, 1, 0) * np.sin(v)) * .84 for v in np.linspace(0, 2 * np.pi, 33)], .028, 4)

# ---- the head ---------------------------------------------------------------------------------------------------------------------------------------------------------
HC, HK = V(.45, 7.85, 2.45), 1.28; a.bone("head", "spine0", at(pos(LEN))); a.bone("jaw", "head", HC + V(0, -.25, .1) * HK); q0 = lambda p: (p - HC) / HK; H = lambda c: at(HC + V(*c) * HK); box = lambda lo, hi: (H(lo), H(hi))
def put(part, f, lo, hi, h, bone="head", keep=.4): a.shape(part, lambda p: f(q0(p)) * HK, *box(lo, hi), h * HK, bone, keep)
def face_(q):
    r = sx(q); z = q[..., 2]; d = ell(q, (0, .05, -.05), (.50, .44, .58)); d = smin(d, cap(q, (0, .02, .30), (0, -.02, 1.35), .36, .235), .15); d = smin(d, ell(q, (0, .03, 1.42), (.30, .185, .22)), .08)
    d = smin(d, ell(r, (.20, .16, 1.46), (.125, .115, .16)), .05); d = smin(d, cap(r, (.10, .30, .72), (.42, .46, .22), .085, .13), .08); d = smin(d, ell(r, (.42, -.08, .12), (.17, .24, .34)), .10)
    d = smin(d, cap(q, (0, .33, .50), (0, .22, 1.25), .075, .055), .06) + .014 * np.sin(z * 26) * ss(.55, .8, z) * ss(.10, .22, q[..., 1]); d = smax(d, -ell(r, (.235, .15, 1.60), (.062, .058, .13)), .02)
    return smax(d, np.where(z > .10, -.115 - q[..., 1] - .05 * np.sin((z - .1) * 3.6), -9), .03)
A_, B_ = (-.85, -.55, -.75), (.85, .75, 1.85); put("scale", face_, A_, B_, .024)
put("belly", paint(face_, lambda q: np.maximum(q[..., 1] + .02 - .035 * np.sin(q[..., 2] * 9), .35 - q[..., 2]), .018), A_, B_, .022)
def eye(q, g=0.): x, y = q[..., 2] - .55, q[..., 1] - .235; c_, s_ = np.cos(-.32), np.sin(-.32); u, v = x * c_ - y * s_, x * s_ + y * c_; return np.maximum(np.hypot(u / (.165 + g), v / (.088 + g)) - 1, 0 * u - 1) * .09
put("void", lambda q: np.maximum(paint(face_, lambda p: eye(p, .035), .030)(q), .10 - np.abs(q[..., 0])), (-.7, 0, .2), (.7, .6, .9), .014); put("eye", lambda q: np.maximum(paint(face_, eye, .050)(q), .10 - np.abs(q[..., 0])), (-.7, 0, .2), (.7, .6, .9), .012)
put("void", lambda q: np.maximum(paint(face_, lambda p: np.hypot((p[..., 2] - .58) / .030, (p[..., 1] - .225) / .085) * .03 - .03, .064)(q), .10 - np.abs(q[..., 0])), (-.7, 0, .3), (.7, .5, .9), .010)
jaw = lambda q: smax(smin(smin(cap(q, (0, -.30, .10), (0, -.36, 1.20), .33, .19), ell(q, (0, -.34, 1.22), (.22, .13, .17)), .08), cap(sx(q), (.36, -.20, .0), (.20, -.34, .8), .12, .08), .06), q[..., 1] + .235, .03)
put("scale_b", jaw, (-.65, -.85, -.35), (.65, -.15, 1.55), .024, "jaw"); put("belly", paint(jaw, lambda q: q[..., 1] + .44, .016), (-.65, -.85, -.35), (.65, -.3, 1.55), .024, "jaw")
put("tongue", lambda q: least(rope(q, [(0, -.24, .2), (0, -.19, .8), (0, -.13, 1.25), (0, -.20, 1.62)], [.15, .13, .10, .02], .02, 6)), (-.3, -.45, 0), (.3, .1, 1.8), .020, "jaw"); put("mouth", lambda q: ell(q, (0, -.20, .55), (.26, .06, .62)), (-.4, -.3, -.2), (.4, -.1, 1.3), .024, "jaw")
hm, jm = a.faces("head"), a.faces("jaw")
for sd in (-1, 1):
    for k in range(9): z = 1.50 - .125 * k; x = .20 + .055 * min(k, 4) / 2; l_ = (.34 if k == 1 else .15 + .03 * (k % 2)); b = V(*H((sd * x, -.12, z))); crystal(hm, ("claw",), [b, b - V(0, l_ * .5, -.02) * HK, b - V(0, l_, -.01) * HK], [.052 * HK, .040 * HK, 0], 5); b = V(*H((sd * (x - .03), -.27, z - .07))); l_ = .28 if k == 0 else .13; crystal(jm, ("claw",), [b, b + V(0, l_, .02) * HK], [.046 * HK, 0], 5)
    # horns of a stag, copper at the root, lightning at the end
    B = [H((sd * x, y, z)) for x, y, z in ((.24, .38, .02), (.34, .82, -.28), (.62, 1.22, -.62), (.72, 1.72, -.86), (1.00, 2.10, -1.22))]; crystal(hm, ("gold", "gold_b"), B, [.13, .12, .10, .075, .03], 6); hm.tube("copper", [V(*B[0]) - V(0, .04, 0), V(*B[0]) + (V(*B[1]) - V(*B[0])) * .22], .19, 10)
    for i, d, l_ in ((1, (sd * .35, .75, .55), .62), (2, (sd * .9, .45, .15), .70), (3, (-sd * .35, .9, .2), .60)): c = V(*B[i]); e = c + unit(*d) * l_ * HK; crystal(hm, ("gold", "gold_b"), [c, (c + e) / 2 + V(0, .04, 0), e], [.085, .07, .02], 5); bolt(hm, "arc", e, e + unit(*d) * .60 + V(0, .25, 0), 4, .13, .045, .0)
    bolt(hm, "arc", B[4], V(*B[4]) + V(sd * .5, .9, -.4), 5, .16, .055, .0)
    # whiskers of light, longer than its face
    w = [H((sd * x, y, z)) for x, y, z in ((.27, .05, 1.50), (.95, .10, 1.95), (1.55, -.35, 1.75), (2.15, .10, 1.35), (2.75, -.15, .75))]; n = [f"whisk{k}_{'l' if sd > 0 else 'r'}" for k in range(4)]; W_ = a.limb(n, "head", w); wm = a.faces(W_); Z = [V(*c) for c in smooth(w, 6)]; Z = [c + V(0, .09 * (-1) ** i, .04 * (-1) ** i) * (i > 0) for i, c in enumerate(Z)]; wm.tube("arc", Z, list(np.linspace(.062, .008, len(Z))), 4)
    # ears and the mane behind the cheek
    c = V(*H((sd * .46, .26, -.12))); crystal(hm, ("scale_c", "tuft"), [c, c + V(sd * .42, .16, -.22), c + V(sd * .86, .20, -.62)], [.10, .17, 0], 4, .78)
for i in range(46):                                  # the mane: a wreath of tongues round the back of the head, three rows
    k = i % 3; g = (i // 3 + .33 * k) / 15.4 * 2 * np.pi; d = V(np.sin(g), np.cos(g), 0)
    if d[1] < -.86 and k == 0: continue
    b = V(*H((d[0] * (.46 - .04 * k), .03 + d[1] * .42, -.12 - .22 * k))); l_ = (1.0 + .28 * np.sin(i * 2.7) + .22 * k) * (1.12 if d[1] < 0 else .95); e = unit(d[0] * .85, d[1] * .75 + .12, -.75 - .12 * k); crystal(hm, (("tuft", "tuft_b"), ("mane", "mane_b"), ("tuft", "tuft_b"))[k], [b, b + e * l_ * .45 + d * .10, b + e * l_ * .8 + V(0, .06, 0), b + e * l_ * 1.12 + V(0, .30, 0)], [.13, .15, .09, 0], 4, .78)
for i in range(7): x = (i - 3) / 3; b = V(*H((x * .20, -.46, 1.15 - .28 * abs(x)))); l_ = 1.05 - .35 * abs(x); crystal(jm, ("tuft", "tuft_b"), [b, b + V(x * .10, -l_ * .5, .10), b + V(x * .16, -l_, -.12)], [.085, .08, 0], 4, .78)
c = V(*H((0, .50, .42))); crystal(hm, ("spark", "plasma"), [c, c + V(0, .20, .05), c + V(0, .42, .02)], [.11, .12, 0], 4)

# ---- open: arcs from coil to coil, rings, the ten lights -----------------------------------------------------------------------------------------------------------------
m = a.faces(flow)
for (x, p), (y, q) in zip(TOPS, TOPS[1:]): bolt(m, "leap", p, q, 9, .30, .055); bolt(m, "leap", p, (p + q) / 2 + V(0, .9, 0), 5, .22, .040, .0)
for i in range(34): x = rng.uniform(2, LEN - 1); g = rng.uniform(-1.9, 1.9); p = on(x, g, .05); bolt(m, "leap", p, on(min(x + rng.uniform(.6, 1.4), LEN), g + rng.uniform(-.8, .8), .30), 5, .16, .032, .010)
a.bone("halo", "head", H((0, 1.15, -1.1))); halo(a.faces("halo"), H((0, 1.15, -1.1)), 2.6, 3); a.write()

"""Sculpts what grows out of the General in her second form. She lost three children and built a city in which nobody could be taken again; now she will not let go of it, and it has grown into her.
Below the waist she is the beast that carries it: raw flesh under broken porcelain, six legs that end in swords, and the white city like a shell on her back. In her belly a door stands open for the three who do not come home.
Two arms, larger than she is, grow from her shoulders: one still holds a sword, the other an empty place. Eyes watch from wherever the porcelain broke. The only colours are what her children left.
Her own body is showcase/res_general_*.glb. In metres, about ten high, with the ground at 0. Writes godot/showcase/matriarch.glb. Usage: python tools/sculpt/matriarch.py
"""
from finals import *

a = Aspect("matriarch"); a.bone("root", None, (0, 0, 0)); a.bone("body", "root", (0, 3.1, -.9)); a.bone("waist", "body", (0, 4.3, 0)); a.bone("city", "body", (0, 3.6, -2.2)); rng = np.random.default_rng(3)
X, Y, Z = (lambda p: p[..., 0]), (lambda p: p[..., 1]), (lambda p: p[..., 2])
door = lambda x, y, r: np.where(y > 0, np.hypot(x, y) - r, np.maximum(np.abs(x) - r, -1.9 * r - y))                  # the mark of the Restorers
def broken(seeds):
    """Breaks space into pieces: how far a point is from the nearest gap, and which piece it is in."""
    S = np.array(seeds, np.float32)
    def f(p):
        d1 = np.full(p.shape[:-1], 1e9, np.float32); d2 = d1.copy(); k = np.zeros(p.shape[:-1], np.int16)
        for i, c in enumerate(S): d = L(p - c); n = d < d1; d2 = np.where(n, d1, np.minimum(d2, d)); d1 = np.where(n, d, d1); k = np.where(n, i, k)
        return (d2 - d1) / 2, k
    return f
def shell(f, seeds, gone, out=.07, thick=.045, gap=.030, more=None):
    """Porcelain over a shape, broken along the pieces; those in `gone` have fallen off."""
    b = broken(seeds)
    def g(p):
        d = f(p); e, k = b(p); e = gap - e
        for i in gone: e = np.where(k == i, .3, e)
        return smax(np.abs(d - out) - thick, e if more is None else np.maximum(e, more(p)), .02)
    return g
def shards(f, P, r, many, lost, h, bone, box, seed, keep, both=False):
    """Porcelain over a limb, broken into pieces of which some are gone."""
    g = np.random.default_rng(seed); S = []
    for i in range(many): q, d = along(P, (i + .5) / many); u = g.normal(size=3); u = unit(*(u - d * (u @ d))); S += [q + u * r, q - u * r]
    gone = [i for i in range(len(S)) if g.random() < lost]; sh = shell(f, S, gone, .060, .040, .022, keep); a.shape("shell", sh, *box, h, bone, .34, both); a.shape("line", lambda p: np.maximum(sh(p) - .028, np.abs(f(p) - .030) - .018), *box, h, bone, .14, both)
# ---- the beast: flesh, the porcelain that broke over it, and the open door ---------------------------------------------------------------
veins = lambda p: .035 * np.abs(np.sin(X(p) * 5 + 1.7 * np.sin(Z(p) * 2.1) + Y(p) * 1.3)) ** .6 + .018 * np.sin(Y(p) * 11 + 2 * np.sin(X(p) * 4 + Z(p) * 3))
bulk = lambda p: smin(smin(ell(p, (0, 2.85, -2.45), (1.95, 1.45, 2.35)), ell(p, (0, 2.85, .10), (1.25, 1.45, 1.10)), .55), rope(p, [(0, 3.7, .05), (0, 4.35, -.04), (0, 4.66, -.08)], [.80, .42, .20], .05, 6), .45)
DY = 2.75; hole = lambda p, g=0.: np.maximum(door(X(p), Y(p) - DY, .60 + g), .35 - Z(p)); B = ((-2.4, .9, -5.2), (2.4, 5.2, 1.6))
a.shape("flesh", lambda p: smax(bulk(p) - veins(p), -hole(p), .05), *B, .045, lambda v: (lambda k: {"body": 1 - k, "waist": k})(ss(3.9, 4.7, v[:, 1])), .42)
seeds = []
while len(seeds) < 46:
    u = unit(*rng.normal(size=3)); c = V(u[0] * 1.95, 2.85 + u[1] * 1.45, -2.45 + u[2] * 2.35) if len(seeds) < 30 else V(u[0] * 1.25, 2.85 + u[1] * 1.45, .1 + abs(u[2]) * 1.1)
    if all(np.linalg.norm(c - s) > .62 for s in seeds) or rng.random() < .02: seeds.append(c)
GONE = (2, 7, 11, 16, 21, 25, 33, 38)
sh = shell(bulk, seeds, GONE, more=lambda p: most(Y(p) - 4.15, .10 - hole(p, .14), *[r * 1.5 + .05 * np.sin(Y(p) * 9 + X(p) * 7) - L(p - c) for c, r in EYES])); a.shape("shell", sh, *B, .040, "body", .34)
a.shape("line", lambda p: np.maximum(np.abs(bulk(p) - .035) - .020, sh(p) - .035), *B, .046, "body", .25)
a.shape("frame", lambda p: smax(np.maximum(np.abs(door(X(p), Y(p) - DY, .70)) - .10, np.abs(bulk(p) - .06) - .15), .3 - Z(p), .03), (-1.2, 1, 0), (1.2, 4, 1.7), .030, "body", .3); a.shape("light", lambda p: np.maximum(np.abs(door(X(p), Y(p) - DY, .84)) - .028, np.maximum(np.abs(bulk(p) - .10) - .055, .3 - Z(p))), (-1.3, 1, 0), (1.3, 4, 1.7), .026, "body", .3)
a.shape("glow", lambda p: np.maximum(door(X(p), Y(p) - DY, .64), np.abs(Z(p) - .42) - .04), (-.8, 1.4, .2), (.8, 3.6, .6), .040, "body", .2)
m = a.faces("body"); brick(m, "frame", -.78, .78, 1.52, 1.68, .40, 1.42, .04)
for i in range(9):                                    # ribs of flesh that grew round the door, like fingers that will not open
    s = 1 if i % 2 else -1; y = 1.75 + .23 * i; r = .30 + .10 * np.sin(i * 2.1); m.tube("root", smooth([(s * 1.12, y - .10, .62), (s * .98, y, 1.12), (s * .74, y + .05, 1.34), (s * (.74 - r), y + .02, 1.38)], 5), np.linspace(.12, .025, 16), 6)
# what the children left: a ribbon with a star, a ribbon with a flower, a little green car
for x, y, c in ((-.27, 3.02, "star"), (.27, 2.80, "bloom")):
    q = V(x, y, 1.02); m.tube("red", [q + V(0, .50, 0), q + V(0, .16, 0)], .035, 4); pts = [q + V(np.sin(t), np.cos(t), 0) * (.22 if i % 2 == 0 else .10 if c == "star" else .16) for i, t in enumerate(np.linspace(0, 2 * np.pi, 11 if c == "star" else 13)[:-1])]
    for u, w in zip(pts, pts[1:] + pts[:1]): m.face("gold" if c == "star" else "red", u, w, q + V(0, 0, .09), out=(0, 0, 1)); m.face("gold" if c == "star" else "red", u, w, q - V(0, 0, .05), out=(0, 0, -1))
    if c == "bloom": orb(m, "gold", q + V(0, 0, .07), .065, 8)
brick(m, "green", -.30, .30, 1.78, 1.94, .98, 1.26, .04); brick(m, "green", -.15, .17, 1.92, 2.08, 1.01, 1.23, .04)
for x in (-.18, .18):
    with m.at(x, 1.77, 1.24, lean=np.pi / 2): m.turned("night", [(0, 0), (.085, 0), (.085, .06), (0, .06)], 10)
# ---- eyes, where the porcelain broke -------------------------------------------------------------------------------------------------------
EYES = []                                             # the porcelain leaves them free
def surface(c, d, f=bulk):
    c, d = V(*c), unit(*d)
    for k in np.linspace(2.6, -.6, 320):
        if f((c + d * k)[None])[0] < 0: return c + d * k
def eye(n, up, c, d, r, both=False):
    """An eye that looks along d, with a keyhole for its pupil, in a lid of flesh."""
    M = frame(d); C = V(*c); a.bone(n, up, C); m = a.faces(n); o = lambda x, y, z: C + M @ V(x, y, z) * r; orb(m, "white", C, r, 14); T = np.linspace(0, 2 * np.pi, 21)[:-1]
    m.face("iris", *[o(.60 * np.sin(t), .60 * np.cos(t), .92) for t in T], out=d); m.face("pupil", *[o(.17 * np.sin(t), .14 + .17 * np.cos(t), .98) for t in T], out=d); m.face("pupil", o(-.08, .08, .985), o(.08, .08, .985), o(.15, -.36, .955), o(-.15, -.36, .955), out=d)
    a.shape("root", lambda p: (lambda q: smax(np.abs(L(q) - 1.10) - .14, .56 - np.abs(q[..., 1]) + .30 * q[..., 0] ** 2 - 9 * (q[..., 2] < 0), .06) * r)((p - C) @ M / r), C - r * 1.4, C + r * 1.4, r * .085, n, .4)
k_ = 0
for c, d, r in (((-1.0, 3.55, .6), (-.35, .25, 1), .34), ((1.02, 3.20, .6), (.45, .10, 1), .28), ((-1.15, 2.35, .3), (-.75, -.05, 1), .22), ((1.05, 2.10, .3), (.7, -.15, 1), .20), ((.62, 4.00, .3), (.30, .40, 1), .19), ((-1.95, 2.9, -1.6), (-1, .1, .55), .36), ((1.95, 2.8, -1.7), (1, .1, .55), .36), ((1.6, 2.6, -3.9), (1, .1, -.3), .30), ((-1.6, 2.7, -3.9), (-1, .1, -.3), .30), ((0, 2.9, -4.8), (.1, .1, -1), .40)):
    b = surface(c, d); eye(f"eye{k_}", "body", b - unit(*d) * r * .30, d, r); k_ += 1; EYES.append((b, r))
# ---- six legs that end in swords --------------------------------------------------------------------------------------------------------------
for n, (H, K, F, T_) in enumerate((((.95, 2.95, .35), (2.75, 4.55, 1.75), (3.55, 1.85, 3.00), (3.75, .0, 3.45)), ((1.55, 3.05, -1.7), (3.75, 5.05, -1.5), (5.05, 2.0, -1.2), (5.45, .0, -1.0)), ((1.35, 3.0, -3.5), (3.10, 4.75, -4.7), (4.10, 1.9, -5.9), (4.40, .0, -6.35)))):
    N = [f"leg{n}a_", f"leg{n}b_"]; w = a.limbs(N, "body", [H, K, T_]); H, K, F, T_ = map(lambda c: V(*c), (H, K, F, T_)); up = lambda p, H=H, K=K: rope(p, [at(H), at((H + K) / 2 + V(0, .22, 0)), at(K)], [.40, .34, .22], .05, 6); lo = lambda p, K=K, F=F: rope(p, [at(K), at((K + F) / 2 + V(.12, .1, 0)), at(F)], [.24, .33, .15], .05, 6)
    b0, b1 = around([H, K], .75), around([K, F], .6); a.shape("flesh", lambda p, up=up: up(p) - .5 * veins(p * 1.6), *b0, .036, w, .4, True); a.shape("flesh", lambda p, lo=lo, K=K: smin(lo(p), L(p - K) - .30, .1) - .4 * veins(p * 1.8), *b1, .034, w, .4, True)
    shards(up, (H, (H + K) / 2 + V(0, .22, 0), K), .33, 5, .30, .034, N[0], b0, 20 + n, lambda p, H=H, K=K: (.20 - ((p - H) @ (K - H)) / float((K - H) @ (K - H))) * 2.5, True); shards(lo, (K, (K + F) / 2 + V(.12, .1, 0), F), .28, 5, .26, .032, N[1], b1, 40 + n, lambda p, K=K: .34 - L(p - K), True)
    m = a.faces(N[1], True); d = unit(*(T_ - F)); s_ = unit(*np.cross(d, V(0, 0, 1))); n_ = np.cross(s_, d); q = [F - d * .15, F + d * .45, T_ - d * .35, T_]; W_ = [.13, .24, .17, 0]; 
    for i in range(3):
        for u in (1, -1):
            for v in (1, -1): m.face("blade", q[i] + n_ * .10 * u * (W_[i] > 0), q[i] + s_ * W_[i] * v, q[i + 1] + s_ * W_[i + 1] * v, q[i + 1] + n_ * .10 * u * (W_[i + 1] > 0), out=n_ * u + s_ * v * .5)
    m.tube("frame", [F - d * .16, F + d * .02], [.24, .20], 8); m.tube("light", [F + d * .02, F + d * .07], .215, 8)
    h = a.faces(N[1], True); e = unit(*(K - (H + F) / 2)); crystal(h, ("shell", "shell"), [K + e * .10, K + e * .45, K + e * (1.05 - .12 * n)], [.27, .17, 0], 7)      # a spur on each knee
for s, q in ((1, "l"), (-1, "r")):                     # one more eye on each front leg
    f = lambda p, s=s: rope(p, [(s * .95, 2.95, .35), (s * 1.85, 3.97, 1.05), (s * 2.75, 4.55, 1.75)], [.40, .34, .22], .05, 6); d = (s * -.10, .12, 1); b = surface((s * 2.05, 4.10, 1.2), d, f); eye(f"eye{12 if s > 0 else 13}", f"leg0a_{q}", b + V(0, 0, .02), d, .27)
# ---- the white city on her back ------------------------------------------------------------------------------------------------------------------
def house(c, up, face_, w, dp, h, roof, tower=False, warm=0):
    """A white house, or a tower, that stands along `up` and looks along `face_`."""
    m = a.faces("city"); M = frame(face_, up) if abs(unit(*up) @ unit(*face_)) < .3 else frame(np.cross(np.cross(up, face_), up), up); C = V(*c); o = lambda x, y, z: C + M @ V(x, y, z)
    def box(part, x, y0, y1, z, x1=None, z1=None):
        x1, z1 = x1 if x1 is not None else x, z1 if z1 is not None else z; b = [(-x, -z), (x, -z), (x, z), (-x, z)]; t = [(-x1, -z1), (x1, -z1), (x1, z1), (-x1, z1)]
        for i in range(4): j = (i + 1) % 4; n = V(b[i][0] + b[j][0], 0, b[i][1] + b[j][1]); m.face(part, o(b[i][0], y0, b[i][1]), o(b[j][0], y0, b[j][1]), o(t[j][0], y1, t[j][1]), o(t[i][0], y1, t[i][1]), out=M @ n)
        if min(x1, z1) > .01: m.face(part, *[o(u, y1, v) for u, v in t], out=M[:, 1])
    box("shell", w, -.5, h, dp); box("frame", w * 1.10, h, h + .07, dp * 1.10); box("roof", w * 1.06, h + .07, h + roof, dp * 1.06, *((.0, .0) if tower else (w * .72, dp * .60)))
    if tower: orb(m, "light", o(0, h + roof + .05, 0), .07, 8)
    rows = max(1, int((h - .15) / .52)); cols = max(1, int(w * 2 / .36))
    for f in range(4):
        R_ = [(0, 1), (1, 0), (0, -1), (-1, 0)][f]; half, out = (w, dp) if f % 2 == 0 else (dp, w); n = V(R_[0], 0, R_[1]); s_ = V(R_[1], 0, -R_[0]); cs = max(1, int(half * 2 / .36))
        for r in range(rows):
            for k in range(cs):
                x = (k - (cs - 1) / 2) * .36; y = .28 + r * .52; g = "window" if (r * 3 + k * 5 + f + warm) % 4 < 2 else "night" if (r + k + warm) % 3 else "light"
                z = out + .012; pt = lambda u, v, z=z: C + M @ (n * z + s_ * (x + u) + V(0, y + v, 0)); m.face(g, pt(-.09, -.15), pt(.09, -.15), pt(.09, .08), pt(.063, .143), pt(0, .17), pt(-.063, .143), pt(-.09, .08), out=M @ n)
top = lambda x, z: next((y for y in np.linspace(5, 2, 200) if bulk(V(x, y, z)[None])[0] < 0), 2.6)
for i, (x, z, w, dp, h, r, tw) in enumerate(((0, -2.3, .52, .52, 4.1, 1.5, True), (-.98, -2.0, .40, .40, 3.0, 1.25, True), (1.02, -2.2, .42, .42, 2.45, 1.15, True), (.10, -3.6, .46, .46, 2.9, 1.2, True), (-1.15, -3.3, .42, .50, 1.5, .42, False), (1.10, -3.4, .46, .46, 1.25, .42, False), (-.62, -1.25, .36, .36, 1.15, .38, False), (.70, -1.30, .38, .36, .95, .38, False), (-.60, -4.25, .42, .36, .95, .36, False), (.75, -4.3, .38, .36, .80, .36, False), (-1.62, -2.55, .34, .46, .95, .36, False), (1.64, -2.75, .34, .46, .85, .36, False), (-1.45, -1.55, .30, .34, .80, .34, False), (1.45, -1.5, .30, .34, .95, .34, False))):
    house((x, top(x * .92, z) - .05, z), (x * .20, 1, (z + 2.4) * .10), (x * .25, 0, 1), w, dp, h, r, tw, i)
# ---- what is left of her coat, over the place where she ends and the beast begins -------------------------------------------------------------------
m = a.faces("waist")
for k, (y, r0, l, w, n_, part, tip) in enumerate(((4.62, .36, 1.75, .36, 12, "shell", "line"), (4.76, .33, 1.10, .27, 11, "line", "shell"), (4.86, .30, .62, .20, 11, "shell", None))):
    for i in range(n_):
        t = (i + .5 * (k % 2)) * 2 * np.pi / n_; u = V(np.sin(t), 0, np.cos(t)); blade(m, part, u * r0 + V(0, y, 0), u * (.75 + .12 * k) + V(0, -1, 0), u, l * (1 + .10 * np.cos(i * 2.3)) * (.62 if k == 0 and u[2] > .8 else 1), w, .10, 6, "light" if k == 0 else "frame", tip)
# cables of silver from her nape into the city
for i in range(9):
    t = (i - 4) / 4; m.tube("silver", smooth([(t * .10, 5.70, -.26), (t * .55, 5.55 - .1 * (i % 2), -.80), (t * 1.0, 4.95, -1.25), (t * 1.35, 4.15, -1.65 - .2 * (i % 3))], 5), np.interp(np.linspace(0, 1, 16), [0, .4, 1], [.035, .075, .06]), 6)
# ---- two arms, larger than she is: one for the sword, one for an empty place ----------------------------------------------------------------------------
def arm(q, A, fing, up, k, curl):
    A = [V(*c) for c in A]; w = a.limb([f"arm0_{q}", f"arm1_{q}"], "waist", A); fl = lambda p: smin(rope(p, [at(A[0]), at((A[0] + A[1]) / 2 + V(0, .15, 0)), at(A[1]), at((A[1] + A[2]) / 2), at(A[2])], [.16, .27, .23, .29, .17], .04, 6), L(p - A[1]) - .27, .1); bx = around(A, .75); a.shape("flesh", lambda p: fl(p) - .5 * veins(p * 1.6), *bx, .032, w, .42)
    mid = (A[0] + A[1]) / 2 + V(0, .15, 0); b0, b1 = around([A[0], A[1]], .6), around([A[1], A[2]], .6); shards(fl, (A[0], mid, A[1]), .24, 4, .55, .030, f"arm0_{q}", b0, 61 if q == "l" else 62, lambda p: np.maximum(.55 - L(p - A[0]), L(p - A[0]) - L(A[1] - A[0]) + .25))
    e = unit(*(A[2] - A[1])); ln = float(L(A[2] - A[1])); t = lambda p: (p - A[1]) @ e; cuff = lambda p: np.abs(fl(p) - .06 - .16 * np.clip(t(p) / ln - .5, 0, 1)); shards(fl, (A[1], (A[1] + A[2]) / 2, A[2]), .27, 4, .30, .030, f"arm1_{q}", b1, 71 if q == "l" else 72, lambda p: np.maximum(.32 - t(p), t(p) - ln * .66))
    a.shape("shell", lambda p: smax(cuff(p) - .040, np.maximum(ln * .70 - t(p), t(p) - ln * .97), .02), *b1, .030, f"arm1_{q}", .34); a.shape("light", lambda p: np.maximum(cuff(p) - .055, np.abs(t(p) - ln * .91) - .028), *b1, .026, f"arm1_{q}", .3)      # what is left of her sleeve
    d = unit(*(A[2] - A[1])); f, b_ = hand_of(A[2] + d * .30, fing, up, k, curl, .92); a.bone(f"hand_{q}", f"arm1_{q}", A[2]); a.shape("glove", f, *b_, .022, f"hand_{q}", .4); return A[2] + d * .30
arm("l", ((.42, 5.35, -.35), (2.65, 6.75, -.20), (2.75, 4.95, 2.00)), (-.88, -.12, .45), (-.1, -1, .1), .92, .55)
D = unit(-.50, -.80, -.25); HOLD = unit(-.10, -.35, .93); PALM = np.cross(D, HOLD)      # the sword lies across the palm
G0 = arm("r", ((-.42, 5.35, -.35), (-2.85, 7.05, -.55), (-3.45, 5.65, 1.45)), HOLD, PALM, .92, 1.0)
eye(f"eye{k_}", "arm1_l", (2.68, 6.70, .06), (.05, -.12, 1), .27); eye(f"eye{k_ + 1}", "arm1_r", (-2.88, 6.98, -.28), (-.05, -.12, 1), .27)
# ---- the sword ------------------------------------------------------------------------------------------------------------------------------------------------
M0 = frame(HOLD, PALM); G = G0 + M0 @ V(0, -.30, 1.02) * .92 + D * .22; M = frame(D, (0, 1, .2)); a.bone("sword", "hand_r", G); into = lambda p: (p - G) @ M / .72; SB = around([G - D * 1.2, G + D * 6.4], .85)
bl = lambda p: (lambda q: (lambda w: np.maximum(np.maximum(np.abs(q[..., 1]) * .8 + np.abs(q[..., 0]) * .20 - .20 * w / .42, np.abs(q[..., 0]) - w), np.maximum(.75 - q[..., 2], q[..., 2] - 8.4)))(np.interp(q[..., 2], [.7, 1.2, 7.0, 8.4], [.40, .50, .46, .01]).astype(np.float32)))(into(p)) * .72
a.shape("blade", lambda p: np.maximum(bl(p), -np.maximum(np.abs(into(p)[..., 0]) - .08, np.abs(into(p)[..., 2] - 4.2) - 2.9) * .72), *SB, .030, "sword", .35); a.shape("light", lambda p: (lambda q: np.maximum(np.maximum(np.abs(q[..., 0]) - .085, np.abs(q[..., 1]) - .10), np.abs(q[..., 2] - 4.2) - 2.88))(into(p)) * .72, *SB, .026, "sword", .3)
a.shape("frame", lambda p: (lambda q: least(np.maximum(np.abs(door(q[..., 0], q[..., 2] - .30, .42)) - .085, np.abs(q[..., 1]) - .13), np.maximum(np.hypot(q[..., 0], q[..., 1]) - .13, np.abs(q[..., 2] + .45) - .85), L(q - V(0, 0, -1.38)) - .20, np.maximum(np.hypot(q[..., 1], q[..., 2] - .72) - .12, np.abs(q[..., 0]) - .95)))(into(p)) * .72, *SB, .026, "sword", .3); orb(a.faces("sword"), "lamp", G + D * .23, .13, 10)
a.write()

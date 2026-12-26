"""Sculpts Vitral, the third of the ten aspects (Hod, Splendour: knowledge, speech, illusion): a cuttlefish of stained glass as long as a street, which floats between the castle and the village and drinks the light.
Cuttlefish speak with the colours of their skin, and deceive with them too. Its coat is six church windows; each has a false sun in it. When it opens, the six part like a flower round its head and the light it stole shows.
In units of ten metres, floating round the origin. Writes godot/showcase/vitral.glb. Usage: python tools/sculpt/vitral.py
"""
from aspect import *

a = Aspect("vitral"); a.bone("root", None, (0, 0, 0)); a.bone("body", "root", (0, 0, 0)); a.bone("head", "body", (0, 0, .45))
MC, MR, TAIL, LIP = (0, .02, -1.70), (1.42, .86, 2.30), V(0, .02, -3.85), .22
mantle = lambda p: smin(ell(p, MC, MR), cap(p, (0, .02, -3.2), (0, .10, -4.35), .34, .03), .35)
def shell(phi, z, out=0.):                          # a point of the coat: phi round the body from +x, z along it
    d = V(np.cos(phi), np.sin(phi) * MR[1] / MR[0], 0); lo, hi = 0., 2.
    for _ in range(16): m = (lo + hi) / 2; lo, hi = (m, hi) if mantle((V(0, .02, z) + d * m)[None])[0] < 0 else (lo, m)
    return V(0, .02, z) + d * lo + unit(d[0], d[1] * 1.6, .001) * out

# ---- the coat: six petals, each hung on the tail -------------------------------------------------------
SIX = np.pi / 3; ZS = np.linspace(LIP - .03, -3.62, 12)
for k in range(6):
    n = f"petal{k}"; a.bone(n, "body", TAIL); c = k * SIX
    def off(p, c=c): r = np.hypot(p[..., 0], (p[..., 1] - .02) * 1.65); w = (np.arctan2((p[..., 1] - .02) * 1.65, p[..., 0]) - c + np.pi) % (2 * np.pi) - np.pi; return (np.abs(w) - SIX / 2) * np.minimum(r, 1.2) * .7 + .012
    arch = lambda p, c=c: (lambda w: p[..., 2] - LIP - .20 * np.cos(np.clip(w / (SIX / 2), -1, 1) * np.pi / 2) + .10)((np.arctan2((p[..., 1] - .02) * 1.65, p[..., 0]) - c + np.pi) % (2 * np.pi) - np.pi)
    lo, hi = ((-1.6, -1.0, -4.45), (1.6, 1.0, .50))
    a.shape("skin", lambda p, o=off, e=arch: most(np.abs(mantle(p) + .045) - .045, o(p), e(p)), lo, hi, .030, n)
    a.shape("lining", lambda p, o=off, e=arch: most(np.abs(mantle(p) + .105) - .012, o(p) + .04, e(p) + .05), lo, hi, .032, n, .2)
    m = a.faces(n); g = .012; NC = 4
    for i, (z0, z1) in enumerate(zip(ZS, ZS[1:])):
        for j in range(NC + i % 2):
            e = lambda t: c + SIX * .455 * np.clip((t * 2 / NC - 1) if i % 2 == 0 else ((t - .5) * 2 / NC - 1), -1, 1)
            p0, p1 = e(j) + g, e(j + 1) - g; za, zb = z0 - .018, z1 + .018; mid = (p0 + p1) / 2
            if p1 - p0 < .03: continue
            wave = abs(((mid - c + np.pi) % (2 * np.pi)) - np.pi) / (SIX / 2); part = "glass_" + "abcdef"[int(np.clip(round(1.2 + i * .42 + wave * 1.3 - .6 * ((i + j) % 2)), 0, 5))]
            q = [[shell(p0 + (p1 - p0) * u, za + (zb - za) * v, .022) for u in (0, .5, 1)] for v in (0, 1)]
            for u in (0, 1): m.face(part, q[0][u], q[0][u + 1], q[1][u + 1], q[1][u], out=shell(mid, (za + zb) / 2, 1) - V(0, .02, (za + zb) / 2))
            q = [[shell(p0 + (p1 - p0) * u, za + (zb - za) * v, -.135) for u in (0, 1)] for v in (0, 1)]; m.face(part, q[0][0], q[0][1], q[1][1], q[1][0], out=V(0, .02, (za + zb) / 2) - shell(mid, (za + zb) / 2, 1))
    for s in (-1, 1): m.tube("gold", [shell(c + s * SIX * .478, z, .018) for z in np.linspace(LIP - .02, -3.7, 22)], np.linspace(.034, .014, 22), 5)
    m.tube("gold", [shell(c + SIX * .478 * u, LIP + .13 * np.cos(u * np.pi / 2) - .02, .012) for u in np.linspace(-1, 1, 11)], .036, 6)
    # the false sun: a rosette with a pupil
    zc = -1.18; n0 = unit(*(shell(c, zc, 1.) - shell(c, zc, 0.))); u0 = unit(*(shell(c + .1, zc) - shell(c - .1, zc))); w0 = np.cross(n0, u0)
    def on(r, t):
        q = V(0, 0, zc) + w0 * 0; dz = r * np.cos(t); dp = r * np.sin(t); return shell(c + dp / (1.30 if k % 3 == 0 else 1.05), zc + dz, .040 + .03 * (1 - r / .40))
    ring_ = lambda r, N=24: [on(r, t) for t in np.arange(N + 1) * 2 * np.pi / N]
    for r, w in ((.40, .030), (.25, .018), (.115, .018)): m.tube("gold", ring_(r), w, 5)
    for x0, x1, N, parts in ((.265, .385, 12, ("sun_b", "sun_c")), (.13, .238, 12, ("sun_a", "sun_b"))):
        for i in range(N):
            t0, t1 = (np.array([i, i + 1]) + (.5 if x0 < .2 else 0)) * 2 * np.pi / N + np.array([.05, -.05]); m.face(parts[i % 2], on(x0, t0), on(x1, t0), on(x1, (t0 + t1) / 2), on(x1, t1), on(x0, t1), out=n0)
    m.face("pupil", *[on(.105, t) for t in np.arange(16) * np.pi / 8], out=n0)
# the fins: a long frill of glass on the two petals at the sides
for side, k in (("l", 0), ("r", 3)):
    s = 1 if side == "l" else -1; FZ = np.linspace(-.05, -3.75, 29); knots = [-.4, -1.3, -2.2, -3.1]
    for i, z in enumerate(knots): a.bone(f"fin{i}_{side}", f"petal{k}", shell(0 if s > 0 else np.pi, z))
    def fw(v, side=side): u = np.interp(-v[:, 2], [-z for z in knots], range(4)); return {f"fin{i}_{side}": np.clip(1 - np.abs(u - i), 0, 1) for i in range(4)}
    m = a.faces(fw)
    def edge(i, r, s=s): z = FZ[i]; b = shell(0 if s > 0 else np.pi, z); wide = .74 * np.sin(np.clip((i + 2.) / 31, 0, 1) * np.pi) ** .6; return b + V(s * wide * r, (.13 * np.sin(i * .95) + .06 * np.sin(i * 1.9)) * r ** 1.3 - .10 * r * r, -.12 * r)
    for i in range(28):
        for j, (r0, r1) in enumerate(((.02, .34), (.37, .66), (.69, .95))):
            for up in (-1, 1): m.face("glass_" + "abcdef"[min(5, j + 1 + (i + j) % 3)], edge(i, r0) - V(0, 0, .012), edge(i, r1) - V(0, 0, .012), edge(i + 1, r1) + V(0, 0, .012), edge(i + 1, r0) + V(0, 0, .012), out=(0, up, 0))
        m.tube("gold", [edge(i, 0), edge(i, .5), edge(i, 1.)], [.020, .012, .010], 4)
    for r, w in ((.355, .011), (.675, .011), (.98, .024)): m.tube("gold", [edge(i, r) for i in range(29)], w, 5)

# ---- the head ----------------------------------------------------------------------------------------------
EYE = V(.60, .34, 1.18); EN = unit(.52, .16, .84); ER = .41
def skull(p):
    q = sx(p); d = smin(ell(p, (0, .02, .62), (.80, .60, .72)), ell(p, (0, -.10, 1.22), (.58, .46, .52)), .25); d = smin(d, L(q - EYE) - ER - .055, .16)
    d = smin(d, cap(p, (0, .60, .1), (0, .56, 1.35), .10, .06), .12); return smax(d, -(L(q - EYE - EN * .10) - ER * .985), .03) - rough(p, .004, .5)
a.shape("skin", skull, (-1.3, -.8, -.2), (1.3, 1.05, 1.95), .022, "head", .35)
a.shape("skin", lambda p: smax(cap(p, (0, -.46, .20), (0, -.72, .98), .24, .15), -cap(p, (0, -.60, .60), (0, -.80, 1.3), .13, .13), .03), (-.4, -1.0, -.1), (.4, -.2, 1.25), .022, "head")
for s in "lr": a.bone("eye_" + s, "head", EYE * V(1 if s == "l" else -1, 1, 1)); a.bone("lid_" + s, "head", EYE * V(1 if s == "l" else -1, 1, 1))
UP = unit(*(V(0, 1, 0) - EN * EN[1])); SD = np.cross(UP, EN); eb = around([EYE], .46)
def disc_(shape, out): return lambda p: (lambda q: most(np.abs(L(q) - ER) - out, shape(q @ SD, q @ UP), -(q @ EN)))(p - EYE)
a.shape("orb", lambda p: L(p - EYE) - ER, *eb, .024, "eye_", both=True)
a.shape("iris", disc_(lambda x, y: np.hypot(x, y) - .27, .010), *eb, .012, "eye_", both=True)
a.shape("iris_b", disc_(lambda x, y: np.abs(np.hypot(x, y) - .27 - .014 * np.sin(np.arctan2(y, x) * 18)) - .020, .014), *eb, .010, "eye_", both=True)
wav = lambda x, y: np.maximum(np.abs(y - .010 + .070 * np.cos(x * 24.0)) - (.052 - .05 * np.abs(x) / .24), np.abs(x) - .225)     # the wavy pupil of a cuttlefish
a.shape("pupil", disc_(wav, .017), *eb, .009, "eye_", both=True)
a.shape("glint", disc_(lambda x, y: np.minimum(np.hypot(x + .10, y - .15) - .045, np.hypot(x - .11, y + .13) - .024), .022), *eb, .010, "eye_", both=True)
a.shape("lid", lambda p: (lambda q: smax(np.abs(L(q) - ER - .032) - .026, (.125 - .9 * (q @ SD) ** 2 + .16 * (q @ SD) - q @ UP) * .9, .015))(p - EYE), *eb, .016, "lid_", both=True)
m = a.faces("head")
for s in (-1, 1):                                    # brows of gold tracery over the eyes
    c = EYE * V(s, 1, 1); n = EN * V(s, 1, 1); sd = np.cross(UP * V(s, 1, 1), n)
    for r, w in ((.455, .030), (.520, .016)): m.tube("gold", [c + (UP * V(s, 1, 1) * np.sin(t) + sd * np.cos(t)) * r * .93 + n * .13 for t in np.linspace(.15, np.pi - .15, 15)], w, 5)
    for i, t in enumerate(np.linspace(.5, np.pi - .5, 5)): d = UP * V(s, 1, 1) * np.sin(t) + sd * np.cos(t); m.tube("gold", [c + d * .47 + n * .13, c + d * (.66 + .10 * (i == 2)) + n * .02], [.030, .004], 5)
for i, (x, y, z, r) in enumerate([(0, .66, .55, .075), (0, .63, .88, .060), (0, .56, 1.18, .048), (.36, .60, .30, .05), (-.36, .60, .30, .05), (.40, .57, .66, .040), (-.40, .57, .66, .040)]): orb(m, "spark", (x, y, z), r)
# a collar of pointed arches between head and coat
m = a.faces("body"); ring_c = lambda r, t, z: V(r * np.cos(t), .02 + r * .66 * np.sin(t), z)
for r, z, w in ((.93, .10, .060), (.99, .02, .034)): m.tube("gold", [ring_c(r, t, z) for t in np.linspace(0, 2 * np.pi, 49)], w, 6)
for i in range(24):
    t = (i + .5) * np.pi / 12; h = .30 if i % 2 else .20; m.tube("gold", [ring_c(.97, t - .10, .05), ring_c(1.05, t - .055, .05 + h * .6), ring_c(1.09, t, .05 + h), ring_c(1.05, t + .055, .05 + h * .6), ring_c(.97, t + .10, .05)], .017, 5); orb(m, "spark" if i % 2 else "gold", ring_c(1.10, t, .06 + h), .034, 8)

# ---- eight arms and two long tentacles that end in lamps -----------------------------------------------
ARMS = [[(.20, -.10, 1.60), (.72, -.02, 2.06), (1.34, .34, 2.30), (1.86, .98, 2.25), (2.06, 1.66, 2.05), (1.74, 2.02, 2.00)],
        [(.30, -.20, 1.55), (.80, -.30, 2.02), (1.40, -.38, 2.22), (1.98, -.10, 2.20), (2.36, .32, 2.10), (2.22, .66, 2.05)],
        [(.25, -.32, 1.52), (.58, -.72, 1.98), (.98, -1.26, 2.20), (1.40, -1.66, 2.10), (1.84, -1.72, 2.00), (2.02, -1.42, 2.05)],
        [(.10, -.36, 1.52), (.24, -.86, 1.90), (.36, -1.46, 2.05), (.30, -2.02, 2.12), (.48, -2.46, 2.36), (.78, -2.42, 2.56)]]
AR = [.160, .145, .118, .086, .052, .015]
def curve(P, n=8): return [V(*c) for c in smooth(P, n)]
for i, P in enumerate(ARMS):
    w = a.limbs([f"arm{i}{j}_" for j in range(5)], "head", P); a.shape("skin", lambda p, P=P: rope(p, P, AR, .04, 6) - .010 * np.sin(L(p - V(0, 0, 1.4)) * 26), *around(P, .26), .024, w, .4, True)
    C = curve(P); m = a.faces(w, True); mid = np.mean(C, 0); rad = np.interp(np.linspace(0, 1, len(C)), np.linspace(0, 1, 6), AR)
    for k in range(3, len(C) - 2):
        t = unit(*(C[k + 1] - C[k - 1])); inn = (mid + V(0, 0, .25)) - C[k]; inn = unit(*(inn - t * (inn @ t))); sd = np.cross(t, inn)
        for s in (-1, 1): c = C[k] + unit(*(inn + sd * s * .55)) * rad[k] * .96; m.tube("sucker", [c, c + inn * .03], [rad[k] * .34, rad[k] * .26], 7)
        if k % 2 == 0: orb(m, "spark", C[k] - inn * rad[k] * .98, rad[k] * .30, 8)
TEN = [(.40, -.18, 1.40), (.95, -.62, 1.70), (1.52, -1.42, 1.62), (1.72, -2.42, 1.50), (1.98, -3.30, 1.95), (2.22, -3.72, 2.42)]
w = a.limbs([f"long{j}_" for j in range(5)], "head", TEN); a.shape("skin", lambda p: rope(p, TEN, [.10, .075, .060, .055, .060, .05], .03, 6), *around(TEN, .2), .022, w, .4, True)
C = curve(TEN); m = a.faces(w, True)
for k in range(4, len(C) - 1, 3): orb(m, "spark", C[k], .092, 8)
E_ = V(*TEN[-1]); m = a.faces("long4_", True)
with m.at(*(E_ + V(0, -.52, .08))):                  # a lantern of glass, its lure
    m.turned("gold", [(.0, -.52), (.05, -.42), (.12, -.36)], 8); m.turned("gold", [(.21, .34), (.24, .40), (.16, .50), (.05, .66), (0, .70)], 8)
    for i in range(8):
        t0, t1 = i * np.pi / 4, (i + 1) * np.pi / 4
        for r0, y0, r1, y1, prt in ((.12, -.36, .27, -.02, "sun_b"), (.27, -.02, .21, .34, "sun_a")): f = lambda r, t, y: (r * np.sin(t), y, r * np.cos(t)); m.face(prt, f(r0, t0 + .04, y0), f(r0, t1 - .04, y0), f(r1, t1 - .04, y1), f(r1, t0 + .04, y1), out=(np.sin((t0 + t1) / 2), 0, np.cos((t0 + t1) / 2)))
        m.tube("gold", [(.12 * np.sin(t0), -.36, .12 * np.cos(t0)), (.275 * np.sin(t0), -.02, .275 * np.cos(t0)), (.21 * np.sin(t0), .34, .21 * np.cos(t0))], .018, 4)
# the beak, in the ring of arms
a.shape("beak", lambda p: smin(cap(p, (0, -.22, 1.55), (0, -.30, 1.96), .15, .02), cap(p, (0, -.36, 1.5), (0, -.42, 1.82), .12, .03), .02), (-.25, -.6, 1.3), (.25, .05, 2.05), .014, "head")

# ---- inside: a prism that breaks the stolen light, three rings that turn, the ten lights -------------------
K = V(0, .02, -.95); a.bone("core", "body", K); a.bone("halo", "body", (0, .5, -1.9))
for i in range(3): a.bone(f"ring{i}", "body", K)
m = a.faces("core")
with m.at(*K):
    for i in range(6):
        t0, t1 = i * np.pi / 3, (i + 1) * np.pi / 3
        for y, s in ((1.05, 1), (-1.05, -1)): m.face(("core", "core_b", "core_c")[i % 3], (.42 * np.sin(t0), 0, .42 * np.cos(t0)), (.42 * np.sin(t1), 0, .42 * np.cos(t1)), (0, y, 0), out=(np.sin((t0 + t1) / 2), s * .3, np.cos((t0 + t1) / 2)))
for i, R in enumerate((.80, 1.05, 1.30)):
    m = a.faces(f"ring{i}")
    with m.at(*K, lean=(0, 1.2, .5)[i], roll=(1.4, .3, .9)[i]):
        m.tube("ring", [(R * np.sin(t), 0, R * np.cos(t)) for t in np.linspace(0, 2 * np.pi, 41)], .030, 5)
        for t in np.arange(8) * np.pi / 4: orb(m, ("core", "core_b", "core_c")[i], (R * np.sin(t), 0, R * np.cos(t)), .07, 8)
halo(a.faces("halo"), (0, .5, -1.9), 3.3, 8)
a.write()

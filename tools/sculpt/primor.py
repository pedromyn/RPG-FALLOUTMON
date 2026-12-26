"""Sculpts Primor, the sixth of the ten aspects counted from the crown (Tiferet, Beauty: harmony and balance): a crane of white porcelain with two heads, one the mirror of the other.
It has broken many times and was mended with gold each time; the gold is what holds it up. What it cannot bear is something out of its place. When it opens, the pieces of its body drift apart and only the gold and the light between them keep its shape.
In units of ten metres, with the ground at 0. Writes godot/showcase/primor.glb. Usage: python tools/sculpt/primor.py
"""
from aspect import *

a = Aspect("primor"); a.bone("root", None, (0, 0, 0)); a.bone("body", "root", (0, 4.0, 0)); rng = np.random.default_rng(3)
# ---- the body, broken in pieces that gold holds together ----------------------------------------------------------
def body(p):
    d = smin(ell(p, (0, 4.05, .15), (.92, .92, 1.25)), ell(p, (0, 4.25, -1.15), (.62, .55, 1.05)), .5); q = sx(p)
    return smin(d, cap(q, (.30, 4.45, .75), (.42, 5.00, 1.22), .46, .30), .30)
SEED = [(0, 3.3, .5), (.7, 3.9, .7), (-.7, 3.9, .7), (.75, 4.3, -.1), (-.75, 4.3, -.1), (0, 5.0, .2), (.0, 3.5, -.5), (.55, 4.9, 1.0), (-.55, 4.9, 1.0), (.4, 4.4, -1.2), (-.4, 4.4, -1.2), (0, 4.1, 1.5), (0, 4.5, -2.0), (0, 3.7, -1.5)]
piece = cells(SEED); C0 = V(0, 4.1, 0)
for k, c in enumerate(SEED):
    a.bone(f"piece{k}", "body", c); a.shape("shard", lambda p, k=k: smax(np.maximum(body(p), -(body(p) + .16)), piece(k, .028)(p) + .015 * np.sin(p[..., 0] * 13 + p[..., 1] * 11) * np.sin(p[..., 2] * 12), .012), *around([c], 1.35), .026, f"piece{k}", .3)
a.bone("filling", "body", C0); a.shape("filling", lambda p: body(p) + .035, (-1.4, 2.8, -2.6), (1.4, 5.8, 2.2), .040, "filling", .3)
lines = lambda f, seeds, w: paint(f, lambda p: (lambda D: (D[1] - D[0]) - w)(np.partition(np.stack([L(p + .05 * np.sin(p[..., [1, 2, 0]] * 9) - V(*s)) for s in seeds]), 1, 0)), .040)

# ---- legs: long, red and lacquered, like the gates ------------------------------------------------------------------------
LEG = [(.34, 3.45, -.10), (.40, 2.95, -.12), (.46, 1.62, -.42), (.46, .16, .02), (.46, .02, .5)]
w = a.limbs(["thigh_", "shin_", "shank_", "foot_"], "body", LEG)
a.shape("white", lambda p: smax(cap(p, LEG[0], (.42, 2.62, -.20), .40, .13) - fur(turn_(p, .4, -.1, .3), p[..., 1], .16, .40, .05), 2.40 - p[..., 1], .02), *around(LEG[:2], .75), .022, w, .35, True)
a.shape("red", lambda p: least(cap(p, LEG[1], LEG[2], .075, .085), cap(p, LEG[2], LEG[3], .080, .070), L(p - V(*LEG[2])) - .135), *around(LEG[1:4], .25), .018, w, .3, True)
m = a.faces(w, True)
for y in (2.3, 2.1, 1.15, .95, .75): x = np.interp(y, [.16, 1.62, 2.95], [.46, .46, .40]); z = np.interp(y, [.16, 1.62, 2.95], [.02, -.42, -.12]); m.tube("dark" if y < 1.2 else "gold", [(x, y - .05, z), (x, y + .05, z)], .105, 10)
a.shape("dark", lambda p: least(*[rope(p, [(.46, .20, .02), (.46 + d[0] * .4, .13, .02 + d[1] * .4), (.46 + d[0], .05, .02 + d[1])], [.10, .075, .03], .03, 4) for d in ((0, .95), (.55, .70), (-.55, .70), (0, -.50))]), (-.4, -.1, -.8), (1.3, .5, 1.3), .018, w, .35, True)

# ---- two necks that bend like the two sides of a lyre, two heads that look at you ---------------------------------------------
NECK = [(.40, 4.85, 1.12), (.92, 5.50, 1.62), (1.18, 6.30, 1.42), (.98, 7.12, 1.12), (.62, 7.72, 1.30), (.52, 7.90, 1.62)]
w = a.limbs([f"neck{j}_" for j in range(5)], "body", NECK); a.bone("beak_l", "neck4_l", NECK[5]); a.bone("beak_r", "neck4_r", flip(NECK[5]))
nk = lambda p: rope(p, NECK, [.36, .235, .185, .165, .175, .17], .05, 7)
a.shape("white", nk, *around(NECK, .5), .022, w, .4, True)
a.shape("ink", lambda p: paint(nk, lambda q: most(5.75 + .10 * np.sin(np.arctan2(q[..., 0] - 1.05, q[..., 2] - 1.5) * 5) - q[..., 1], q[..., 1] - 7.10 + .5 * (q[..., 2] - 1.3) - .10 * np.sin(np.arctan2(q[..., 0] - 1.05, q[..., 2] - 1.3) * 4)), .030)(p), *around(NECK, .5), .020, w, .4, True)
a.shape("gold", lines(nk, [(NECK[i][0] + x, NECK[i][1] + y, NECK[i][2] + z) for i in range(5) for x, y, z in ((.2, .1, .2), (-.2, .35, -.1), (.1, .5, -.2))], .022), *around(NECK, .5), .016, w, .4, True)
H = V(.52, 7.93, 1.70); HF = V(-.10, -.10, 1.); F1 = unit(*HF); tip = H + F1 * 1.55 + V(0, -.12, 0)
hb = around([H, tip], .45)
hd = lambda p: smin(ell(p, H, (.235, .235, .32)), cap(p, at(H + F1 * .15), at(H + F1 * .42 - V(0, .03, 0)), .17, .10), .08)
a.shape("white", hd, *hb, .014, "neck4_", .4, True)
a.shape("red", lambda p: paint(hd, lambda q: np.hypot(q[..., 0] - H[0], (q[..., 2] - H[2] - .02) * .8) - .19 + 9 * (q[..., 1] < H[1] + .06), .020)(p), *hb, .012, "neck4_", .4, True)
a.shape("gold", lambda p: smax(cap(p, at(H + F1 * .30), at(tip), .095, .012), H[1] - .055 - .10 * (p[..., 2] - H[2]) - p[..., 1], .01), *hb, .011, "neck4_", .35, True)
a.shape("gold_b", lambda p: smax(cap(p, at(H + F1 * .28 - V(0, .02, 0)), at(tip - F1 * .10 - V(0, .02, 0)), .085, .010), -(H[1] - .070 - .10 * (p[..., 2] - H[2]) - p[..., 1]), .01), *hb, .011, "beak_", .35, True)
for sd in (-1, 1):
    n = unit(sd * .95, .05, .25); c = H + V(sd * .185, .035, .15)
    e = lambda p, c=c: p - c; almond = lambda q, sd=sd: np.maximum(np.abs(q[..., 2]) / .155, np.abs(q[..., 1] - .25 * q[..., 2] * -1) / (.062 * (1 - np.clip(np.abs(q[..., 2]) / .16, 0, .95) ** 2)) ** 1.) * .06 - .06
    a.shape("liner", lambda p, c=c, al=almond: paint(hd, lambda q: al((q - c) * .80), .016)(p), *hb, .009, "neck4_", .5, True)
    a.shape("eye", lambda p, c=c, al=almond: paint(hd, lambda q: al((q - c) * 1.15), .022)(p), *hb, .008, "neck4_", .5, True)
    a.shape("pupil", lambda p, c=c: paint(hd, lambda q: np.hypot(q[..., 1] - c[1], q[..., 2] - c[2] - .02) - .030, .027)(p), *hb, .008, "neck4_", .5, True)
m = a.faces("neck4_", True)                       # crest of long thin feathers of gold
for i, (x, y, z, l) in enumerate(((0, .22, -.05, 1.0), (.08, .20, -.12, .85), (-.08, .20, -.12, .85), (.04, .17, -.2, .65), (-.04, .17, -.2, .65))): c = H + V(x, y, z); m.tube("gold", [c, c + V(x * 1.5, l * .35, -l * .30), c + V(x * 3, l * .60, -l * .75)], [.022, .018, .010], 5); orb(m, "red", c + V(x * 3, l * .62, -l * .78), .045, 8)

# ---- wings: fans of long porcelain blades. Each blade turns by itself, so that the fan opens and shuts ------------------------------
RT = V(.78, 4.72, .35); a.bone("wing_l", "body", RT); a.bone("wing_r", "body", flip(RT)); NB = 12
def blade(i):
    k = i / (NB - 1); ang = np.radians(-28 + 122 * k); l = 3.9 + 1.5 * np.sin(k * np.pi * .8 + .25); return ang, l
for i in range(NB):
    a.bone(f"blade{i}_l", "wing_l", RT); a.bone(f"blade{i}_r", "wing_r", flip(RT)); ang, l = blade(i); d = V(np.cos(ang), np.sin(ang), 0); s = V(-np.sin(ang), np.cos(ang), 0); z0 = -.05 - .055 * i; m = a.faces(f"blade{i}_", True); rows = []
    N = 16
    def q(t, u, up=0., l=l, d=d, s=s, z0=z0): return RT + d * (l * t) + s * u * (.10 + .43 * np.sin(np.clip(t * 1.02, 0, 1) ** .8 * np.pi * .60)) + V(0, 0, z0 - .55 * t * t + up - .07 * u * u)
    T = np.concatenate([np.linspace(.03, .88, N - 4), [.93, .97, .99, 1.]]); wd = lambda t: 1. if t < .9 else np.sqrt(max(0, 1 - ((t - .9) / .1) ** 2))
    for (t0, t1) in zip(T, T[1:]):
        part = "ink" if t0 > .80 else "porcelain"
        for u0, u1 in ((-1, -.33), (-.33, .33), (.33, 1)):
            for f in (1, -1): h = .030 * f; m.face(part, q(t0, u0 * wd(t0), h), q(t0, u1 * wd(t0), h), q(t1, u1 * wd(t1), h), q(t1, u0 * wd(t1), h), out=(0, 0, f))
    m.tube("gold", [q(t, 0, .045) for t in np.linspace(.02, .985, 9)], np.linspace(.050, .016, 9), 5); m.tube("gold", [q(t, wd(t), 0) for t in T], .017, 4); m.tube("gold", [q(t, -wd(t), 0) for t in T], .017, 4)
    for f in (1, -1):                             # lines raked round each other, as in the sand
        for r in (.12, .24, .36): m.tube("rake", [q(.70 + r * .30 * np.cos(t), r * 2.0 * np.sin(t), .034 * f) for t in np.linspace(0, 2 * np.pi, 15)], .009, 3)
        g = np.cumsum(rng.uniform(-.6, .6, 6)); m.tube("gold", [q(.12 + .10 * j, np.clip(g[j], -.9, .9), .036 * f) for j in range(6)], .020, 4)
a.shape("white", lambda p: smin(ell(p, RT + V(.10, .02, -.18), (.62, .52, .55)), cap(p, at(RT), at(RT + V(1.05, .55, -.35)), .34, .14), .2) - fur(p[..., 1] * .9 + p[..., 2] * .4, p[..., 0] * -1., .24, .38, .06), RT + V(-.8, -.9, -1.1), RT + V(1.6, 1.3, .7), .026, "wing_", .4, True)
m = a.faces("wing_", True); m.tube("gold", [RT + V(.05, 0, -.75), RT + V(.05, 0, .32)], .13, 12); orb(m, "red", RT + V(.05, 0, .36), .16, 12)
# tail: a small black fan
a.bone("tail", "body", (0, 4.35, -2.0)); m = a.faces("tail")
for i in range(9):
    t = np.radians(-64 + 16 * i); d = V(np.sin(t), .30 + .25 * np.cos(t), -1.0 * np.cos(t)); d = unit(*d); s = np.cross(d, V(0, 1, 0)); c = V(0, 4.35, -1.95); l = 1.9
    for f in (1, -1): m.face("ink", c + V(0, .01 * f, 0), c + d * l * .6 + s * .20 + V(0, .02 * f, 0), c + d * l * .93 + s * .16 + V(0, .02 * f, 0), c + d * l, c + d * l * .93 - s * .16 + V(0, .02 * f, 0), c + d * l * .6 - s * .20 + V(0, .02 * f, 0), out=(0, f, 0))
    m.tube("gold", [c, c + d * l * .97], .018, 4)

# ---- the light in it, the red sun behind it, the ten lights ----------------------------------------------------------------------
a.bone("core", "body", C0); m = a.faces("core"); orb(m, "core", C0, .42, 14)
for R, ax in ((.70, 0.), (.70, np.pi / 2)):
    with m.at(*C0, lean=np.pi / 2, roll=ax): m.tube("core", [(R * np.sin(t), 0, R * np.cos(t)) for t in np.linspace(0, 2 * np.pi, 33)], .025, 5)
for k, c in enumerate(SEED): a.faces(blend("core", f"piece{k}", 0, 1, 0) if False else (lambda v, k=k, c=c: (lambda t: {"core": 1 - t, f"piece{k}": t})(np.clip(L(v - C0) / L(V(*c) - C0), 0, 1)))).tube("ray", [C0, V(*c)], .022, 4)
a.bone("sun", "body", (0, 7.2, -1.0)); m = a.faces("sun"); SC = V(0, 7.2, -1.0)
m.face("disc", *[SC + V(1.45 * np.sin(t), 1.45 * np.cos(t), -.2) for t in np.arange(48) * np.pi / 24]); m.face("disc", *[SC + V(1.45 * np.sin(t), 1.45 * np.cos(t), -.2) for t in np.arange(48)[::-1] * np.pi / 24])
for r, w in ((1.75, .05), (2.25, .035), (2.85, .025)): m.tube("gold", [SC + V(r * np.sin(t), r * np.cos(t), 0) for t in np.linspace(0, 2 * np.pi, 65)], w, 5)
a.bone("halo", "body", SC); halo(a.faces("halo"), SC, 3.3, 6)
a.write()

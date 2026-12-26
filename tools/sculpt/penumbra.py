"""Design for Hod: Penumbra. The giant is a shadow with a grin, eighty metres high; what casts it is a little golden fox that stands before it and tells its story.
In units of ten metres, ground at 0. Writes godot/showcase/penumbra.glb."""
from canids import *
a = Aspect("penumbra"); a.bone("root", None, (0, 0, 0)); a.bone("body", "root", (0, 1.5, -1.0)); a.bone("chest", "body", (0, 4.2, -.8)); a.bone("neck", "chest", (0, 6.0, -.2)); flow = follow(["body", "chest", "neck"], [(0, .2, -1.1), (0, 3.4, -.9), (0, 6.0, -.2), (0, 7.2, .3)], .6)
def wisp(p): return .16 * np.abs(np.sin(p[..., 1] * 1.7 + 2.2 * np.sin(np.arctan2(p[..., 0], p[..., 2] + 1) * 3 + p[..., 1] * .5))) + .07 * np.sin(p[..., 1] * 5 + p[..., 0] * 4)
def trunk(p):
    d = smin(ell(p, (0, 4.9, -.55), (1.75, 1.35, 1.0)), rope(p, [(.0, 4.4, -.7), (.35, 2.9, -.9), (-.3, 1.5, -.8), (0, .25, .2)], [1.15, .72, .42, .30], .1, 7), .5); d = smin(d, cap(p, (0, 5.4, -.4), (0, 7.0, .35), .92, .55), .4); return d
hide = lambda p: trunk(p) - fur(turn_(p, 0, -.5, 1.2), -p[..., 1] - .2 * np.abs(p[..., 0]), .42, .95, .24) * ss(2.2, 3.8, p[..., 1]) - wisp(p) * ss(4.2, 2.0, p[..., 1])
a.shape("shadow", hide, (-2.5, 0, -2.4), (2.5, 7.9, 1.8), .046, flow, .35)
flat = lambda p: np.maximum(np.abs(p[..., 1] - .05) - .05, np.hypot(p[..., 0] * (1 + .10 * np.sin(p[..., 2] * 3)), (p[..., 2] - .6) * .62) - 1.55 - .38 * np.sin(np.arctan2(p[..., 0], p[..., 2] - .6) * 9 + 1) * np.sin(np.arctan2(p[..., 0], p[..., 2] - .6) * 4)); a.shape("pool", flat, (-2.4, -.02, -2.8), (2.4, .14, 4), .045, "root", .3)
P = [(1.45, 5.3, -.4), (3.0, 4.2, .1), (3.25, 2.3, 1.3), (3.0, 1.45, 2.1)]; w = a.limbs(["arm0_", "arm1_", "hand_"], "chest", P); a.shape("shadow", lambda p: smin(rope(p, P, [.66, .42, .30, .34], .1, 7) - fur(turn_(p, 2.6, .5, .5), -p[..., 1], .30, .8, .17), ell(p, P[3], (.46, .30, .46)), .15), *around(P, .95), .040, w, .35, True)
for i in range(4): s = (i - 1.5) / 1.5; b = V(*P[3]) + V(s * .34, -.05, .30 - .1 * s * s); Q = [b, b + V(s * .22, .22, .55), b + V(s * .32, -.05, 1.05), b + V(s * .34, -.75, 1.35)]; a.limbs([f"claw{i}_"], "hand_", [Q[0], Q[-1]], True); a.shape("shadow", lambda p, Q=Q: rope(p, Q[:3], [.17, .13, .10], .03, 5), *around(Q, .3), .030, f"claw{i}_", .35, True); crystal(a.faces(f"claw{i}_", True), ("grin",), [Q[2] - V(0, -.02, .06), (Q[2] + Q[3]) / 2 + V(0, .05, .12), Q[3]], [.095, .075, 0], 5)
h = Head(a, "head", "neck", (0, 7.55, .75), 1.75, axes(0, .28), long=1.12, ear=1.25, wide=1.05, wool=1.8, parts={"fur": "shadow", "cream": "shadow", "dark": "shadow", "inner": "murk", "teeth": "grin", "mouth": "murk"}).make(slant=.62)
def grin(q): r = sx(q); z = q[..., 2]; y = q[..., 1] + .13 - .30 * np.clip(.45 - z, 0, 1) ** 1.3; tz = (z / .115) % 1; return most(np.abs(y) - .012 - .062 * np.abs(2 * tz - 1), .02 - z, z - 1.12)
h.put("grin", paint(h.skull, grin, .028), (-.75, -.4, 0), (.75, .4, 1.4), h=.5)
m = a.faces(flow); rng = np.random.default_rng(5)
for k in range(26):                                  # eyes that open all over it
    x, y = rng.uniform(-1.4, 1.4), rng.uniform(2.2, 6.0); z = next((z for z in np.linspace(1.6, -.6, 120) if hide(V(x, y, z)[None])[0] < 0), None)
    if z is None: continue
    r = rng.uniform(.08, .20); t = rng.uniform(-.5, .5); u, v = V(np.cos(t), np.sin(t), -.3 * x), V(-np.sin(t), np.cos(t), .2); c = V(x, y, z + .05); q = [c + u * r * 1.6 * np.cos(b) + v * r * .75 * np.sin(b) * abs(np.sin(b)) ** .3 for b in np.linspace(0, 2 * np.pi, 13)[:-1]]; m.face("spy", *q, out=(x * .3, 0, 1)); m.face("spy_b", *[c + V(0, 0, .02) + u * r * .16 * i + v * r * .66 * j for i, j in ((-1, 0), (0, -1), (1, 0), (0, 1))], out=(x * .3, 0, 1))
for k in range(22):                                  # rags of darkness that rise off it
    t = k * 2.4; y = .8 + 5.8 * k / 22; r = .7 + .9 * ss(2, 5, y); c = V(np.sin(t) * r, y, -.8 + np.cos(t) * r * .7); d = V(np.sin(t), .5, np.cos(t) * .6); l = .8 + .5 * np.sin(k * 3.3); crystal(m, ("shadow", "murk"), [c - d * .2, c + d * l * .5, c + d * l + V(0, l * .6, 0)], [.26, .17, 0], 4)
# ---- the real one
a.bone("fox", "root", (0, 0, 3.0)); F = lambda c: V(0, 0, 3.0) + V(*c) * .30
body = lambda q: smax(smin(smin(cap(q, (0, .55, -.25), (0, 1.35, .15), .46, .32), cap(q, (0, 1.3, .15), (0, 1.8, .35), .30, .22), .2), ell(sx(q), (.36, .40, -.05), (.26, .40, .46)), .15), -q[..., 1], .02)
a.shape("gold", lambda p: body((p - V(0, 0, 3.0)) / .30) * .30, F((-.8, 0, -.8)), F((.8, 2.2, .8)), .014, "fox", .4); a.shape("gold", lambda p: cap(sx(p), F((.17, 1.1, .35)), F((.18, .08, .62)), .045, .034), F((-.5, 0, .1)), F((.5, 1.4, 1.0)), .012, "fox", .4)
Head(a, "face", "fox", F((0, 2.15, .55)), .30 * .62, axes(0, .05), ear=1.1, wide=1.1, h=.05, parts={"fur": "gold", "eye": "eye_b"}).make(teeth=False); brush(a, [F(c) for c in ((0, .4, -.5), (.6, .35, -1.0), (1.2, .9, -1.0), (1.3, 1.9, -.6), (.95, 2.7, -.4))], [.05, .11, .15, .13, .02], ["wag0", "wag1"], up="fox", part="gold", h=.018, deep=.05)
m = a.faces("fox"); c = F((0, .02, 0)); [m.tube("web2", [c + V(r_ * np.sin(t), .10, r_ * np.cos(t)) for t in np.linspace(0, 2 * np.pi, 33)], .012, 4) for r_ in (.55, .68)]
a.bone("halo", "chest", (0, 6.6, -1.7)); halo(a.faces("halo"), (0, 6.6, -1.7), 3.3, 8); a.write()

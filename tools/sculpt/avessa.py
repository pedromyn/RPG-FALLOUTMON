"""Sculpts Avessa, what guards the way to something new: the old Tree itself, torn out and turned upside down, which will not let another stand in its place.
Its roots are in the air, its broken branches are its legs, and where it was sawn through, its rings look at you. Ten empty husks still hang from it. When it opens, the sawn end splits along its cracks like a flower, and all its years burn inside.
In units of ten metres, with the ground at 0. Writes godot/showcase/avessa.glb. Usage: python tools/sculpt/avessa.py
"""
from aspect import *

a = Aspect("avessa"); a.bone("root", None, (0, 0, 0)); a.bone("body", "root", (0, 4.2, -.6)); rng = np.random.default_rng(11)
FC = V(0, 4.15, 1.75); FD = unit(0, -.10, 1.); FU = unit(0, 1., .10)            # the sawn end: its middle, where it looks, its top
SPINE = [FC, V(0, 4.45, .3), V(0, 4.9, -1.3), V(0, 5.9, -2.5)]
def bark(p):                                         # deep furrows along the trunk
    an = np.arctan2(p[..., 0], p[..., 1] - 4.4 - .25 * np.maximum(0, -p[..., 2])); u = an * 11 + .9 * np.sin(p[..., 2] * 2.6 + an * 2) + .4 * np.sin(p[..., 2] * 6); return .15 * np.abs(np.sin(u * .5)) ** .6 + .03 * np.sin(an * 37 + p[..., 2] * 5)
trunk0 = lambda p: rope(p, [at(c) for c in SPINE], [1.62, 1.42, 1.30, .95], .1, 9)
trunk = lambda p: smax(trunk0(p) - bark(p) + .10, (p - FC) @ FD, .05)
TB = ((-2.1, 2.2, -4.0), (2.1, 7.4, 2.1))
a.shape("bark", trunk, *TB, .044, "body", .4)
# ---- the sawn end: seven wedges that open like petals; its rings are what it sees with -----------------------------
s_ = np.cross(FU, FD); N = 7; EC = V(.12, .10)
def flat(p): q = p - FC; return q @ s_, q @ FU, q @ FD
WA = np.cumsum([0, .95, .80, 1.0, .85, .95, .80])
def wedge(k, g):
    a0, a1 = WA[k], WA[(k + 1) % N] + (2 * np.pi if k == N - 1 else 0)
    def f(p):
        x, y, z = flat(p); x, y = x - EC[0], y - EC[1]; r = np.hypot(x, y); t = np.arctan2(x, y) + .07 * np.sin(r * 9); mid = (a0 + a1) / 2; h = (a1 - a0) / 2; e = np.abs((t - mid + np.pi) % (2 * np.pi) - np.pi) - h; return np.where(np.abs(e) < 1.3, np.sin(np.clip(e, -1.3, 1.3)) * r, r) + g
    return f, (a0 + a1) / 2
def rings(p): x, y, z = flat(p); x, y = x - EC[0] * .9, y - EC[1] * .9; t = np.arctan2(x, y); return np.hypot(x, y) * (1 + .035 * np.sin(t * 3 + 1) + .02 * np.sin(t * 7)) 
FB = around([FC + s_ * i * 1.75 + FU * j * 1.75 + FD * k for i in (-1, 1) for j in (-1, 1) for k in (-.4, .4)], .05)
for k in range(N):
    f, mid = wedge(k, .018); d = s_ * np.sin(mid) + FU * np.cos(mid); a.bone(f"petal{k}", "body", FC + d * 1.45 + FD * .0); face = lambda p, f=f: most(rings(p) - 1.50, np.abs(flat(p)[2] - .06 - .02 * np.sin(rings(p) * 44)) - .14, f(p), .40 - rings(p))
    a.shape("wood", face, *FB, .026, f"petal{k}", .4)
    a.shape("ring", lambda p, f=f: most(np.abs(flat(p)[2] - .20) - .035, np.abs(every_(rings(p) - .56, .19)) - .022 - .014 * np.sin(np.arctan2(flat(p)[0], flat(p)[1]) * 5), rings(p) - 1.42, f(p) + .02, .46 - rings(p)), *FB, .020, f"petal{k}", .4)
    m = a.faces(f"petal{k}")
    for j in range(4): u = mid + (j - 1.5) * .20; e = s_ * np.sin(u) + FU * np.cos(u); b = FC + s_ * EC[0] + FU * EC[1] + e * (.62 + .22 * (j % 2)) - FD * .05; crystal(m, ("wood", "wood_b"), [b, b - e * .10 - FD * .42], [.075, 0], 4)            # splinters on the inner side
a.bone("eye", "body", FC); O = FC + s_ * EC[0] + FU * EC[1]
a.shape("pit", lambda p: most(np.abs(rings(p) - .42) - .05, np.abs(flat(p)[2] - .02) - .24), *FB, .022, "eye", .4)
m = a.faces("eye"); orb(m, "iris", O + FD * .02, .33, 16); m.tube("pupil", [O + FD * .30 - FU * .22, O + FD * .355, O + FD * .30 + FU * .22], [.004, .075, .004], 6)
a.shape("pit", lambda p: most(rings(p) - 1.46, np.abs(flat(p)[2] + .30) - .05), *FB, .04, "body", .3)
m = a.faces("body")
for k in range(5): r = .50 + k * .22; m.tube("fire", [O - FD * .22 + (s_ * np.sin(t) + FU * np.cos(t)) * r * (1 + .03 * np.sin(3 * t + k)) for t in np.linspace(0, 2 * np.pi, 41)], .045, 5)
# ---- legs: broken branches, three on each side ------------------------------------------------------------------------
LEG = [[(1.05, 4.5, .9), (2.5, 6.35, 1.9), (3.35, 3.4, 3.1), (3.7, .0, 3.9)], [(1.15, 4.7, -.4), (3.25, 6.9, -.3), (4.6, 3.6, .1), (5.3, .0, .5)], [(1.0, 5.0, -1.6), (2.8, 6.6, -2.8), (4.0, 3.2, -3.7), (4.5, .0, -4.5)]]
knot = lambda p, b=.05: b * np.sin(p[..., 1] * 5.3 + p[..., 0] * 4.1) * np.sin(p[..., 2] * 4.7 + p[..., 1] * 2.2) + .025 * np.sin((p[..., 0] + p[..., 2]) * 15)
for i, P in enumerate(LEG):
    w = a.limbs([f"leg{i}a_", f"leg{i}b_", f"leg{i}c_"], "body", P); lo, hi = around(P, .75)
    a.shape("bark", lambda p, P=P: rope(p, P, [.52, .37, .27, .035], .05, 7) - knot(p), lo, (hi[0], hi[1] + .1, hi[2]), .040, w, .38, True)
    K = V(*P[1]); tw = []
    for j, (d, l, r) in enumerate((((.45, .9, -.1), 1.15, .20), ((.9, .35, .35), .75, .14))): d = unit(*(V(*d) + V(0, 0, .3 * (1 - i)))); tw.append([at(K - d * .1), at(K + d * l * .6 + V(0, .06, 0)), at(K + d * l)]); a.shape("bark", lambda p, T=tw[-1], r=r: rope(p, T, [r * 1.3, r, r * .75], .03, 4) - knot(p, .02), *around(tw[-1], .4), .028, f"leg{i}b_", .4, True); m = a.faces(f"leg{i}b_", True); e = V(*tw[-1][2]) + d * r * .5; m.tube("wood", [e, e + d * .06], r * .72, 9); m.tube("ring", [e + d * .055, e + d * .075], r * .38, 9)      # sawn ends
    Q = V(*P[2]); d = unit(*(V(*P[2]) - V(*P[1])))
    for s in (-1, 1): e = Q + V(.2 * s, .5, .12 * s); crystal(a.faces(f"leg{i}c_", True), ("bark_b", "bark"), [e, e + V(.35 * s, .15, .30 * s), e + V(.62 * s, .55, .40 * s)], [.11, .075, 0], 5)
# ---- the roots, high in the air: its mane and its crown ------------------------------------------------------------------
BASE = V(0, 5.9, -2.5)
for i in range(15):
    t = i * 2.399; k = (i + .5) / 15; sp = 1.1 + 3.3 * np.sqrt(k); d = V(np.sin(t) * sp, 0, np.cos(t) * sp * .75 - .6); h = 5.6 - 2.2 * k + .5 * np.sin(i * 3.1); r = .50 - .15 * k; bend = V(np.cos(t), 0, -np.sin(t)) * (.55 if i % 2 else -.55)
    P = [BASE + V(0, -.5, .1), BASE + d * .28 + V(0, h * .30, 0), BASE + d * .62 + bend * .8 + V(0, h * .62, 0), BASE + d * .92 + V(0, h * .80, 0) - bend * .3, BASE + d * 1.18 + bend * .6 + V(0, h * 1.02, 0)]; names = [f"r{i}a", f"r{i}b"]; w = a.limb(names, "body", [P[0], P[2], P[4]])
    twigs = [[P[j] , P[j] + V(*(rng.normal(0, .34, 3))) + d * .10 + V(0, .45, 0), P[j] + V(*(rng.normal(0, .5, 3))) + d * .25 + V(0, .95 + .3 * rng.random(), 0)] for j in (2, 3, 3)]
    a.shape("root", lambda p, P=P, r=r, T=twigs: smin(rope(p, [at(c) for c in P], [r * 1.3, r, r * .72, r * .48, .03], .06, 8) - knot(p, .035), least(*[rope(p, [at(c) for c in q], [r * .36, r * .24, .012], .03, 5) for q in T]), .08), *around(P + [c for q in twigs for c in q], .4), .044, w, .32)
# ---- the ten husks where the aspects used to be --------------------------------------------------------------------------------
HP = [(1.0, 5.6, 1.6), (-1.0, 5.6, 1.6), (1.55, 3.4, 1.2), (-1.55, 3.4, 1.2), (.62, 2.75, .7), (-.62, 2.75, .7), (1.5, 3.7, -.6), (-1.5, 3.7, -.6), (0, 3.2, -.5), (0, 3.7, -1.9)]
for i, c in enumerate(HP):
    if i < 2: continue
    c = V(*c); l = .8 + .5 * ((i * 7) % 5) / 5; b = c - V(0, l + .30, 0); n = f"husk{i}"; a.bone(n, "body", c); m = a.faces(n); m.tube("root", [c + V(0, .3, 0), c - V(0, l * .5, -.05), c - V(0, l, 0)], [.05, .035, .03], 5)
    a.shape("husk", lambda p, b=b, t=i: smax(np.abs(ell(p, b, (.28, .34, .28)) - .02 * np.sin(np.arctan2(p[..., 0] - b[0], p[..., 2] - b[2]) * 8)) - .030, -ell(p, b + V(.14 * np.sin(t), -.12, .22), (.20, .24, .20)), .015), b - .45, b + .45, .018, n, .4); orb(m, "iris", b - V(0, .03, 0), .10, 8)
a.write()

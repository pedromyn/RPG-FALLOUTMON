"""Sculpts the arm of the Champion's second form. He carries no magic; he took his place by beating beasts with his bare hands, and ate from each of them. Now they grow out of the arm that beat them.
His own body stays (showcase/asc_champion_*.glb); this is only what bursts from his right shoulder: raw flesh, plates of his steel city that burst with it, the skulls of the beasts and a mouth.
In metres, for a champion of 3.7 metres, with the ground at 0. Writes godot/showcase/fist.glb. Usage: python tools/sculpt/fist.py
"""
from finals import *

a = Aspect("fist"); a.bone("root", None, (0, 0, 0)); a.bone("breast", "root", (0, 2.95, 0)); rng = np.random.default_rng(5)
S, E, W, K = (-.66, 3.22, -.22), (-3.05, 4.05, -.75), (-3.75, 1.75, 1.05), (-3.55, .95, 2.35)
fl = a.limb(["arm0", "arm1", "hand"], "breast", [S, E, W, K]); PATH = [S, (-1.85, 4.35, -.75), E, (-3.75, 3.0, -.05), W, K]; Q = [V(*q) for q in smooth(PATH, 8)]; TT = np.linspace(0, 1, len(Q))
def way(p):
    """How far along the arm a point lies (0 to 1), and its angle round it."""
    d = np.full(p.shape[:-1], 1e9, np.float32); t = np.zeros_like(d); an = np.zeros_like(d)
    for i, (b, c) in enumerate(zip(Q, Q[1:])):
        l = c - b; k = np.clip((p - b) @ l / (l @ l), 0, 1); r = p - b - k[..., None] * l; e = (r * r).sum(-1); m = e < d; e1 = unit(*np.cross(l, V(.2, .3, 1.))); e2 = np.cross(unit(*l), e1); d = np.where(m, e, d); t = np.where(m, (i + k) / (len(Q) - 1), t); an = np.where(m, np.arctan2(r @ e1, r @ e2), an)
    return t, an
R = [.33, .92, .78, .86, .98, .72]; LUMP = [(-1.35, 4.70, -1.0, .74), (-.80, 4.05, -.95, .50), (-2.05, 4.95, -.95, .60), (-2.60, 4.45, -1.25, .62), (-3.60, 4.10, -.95, .58), (-4.30, 3.15, -.10, .60), (-3.35, 2.85, .55, .55), (-4.45, 2.10, .70, .50), (-1.85, 3.55, -.35, .55), (-3.15, 1.75, 1.45, .50), (-4.25, 1.35, 1.65, .45)]
MO = V(-3.10, 2.62, .95); MD = unit(.55, .25, .95); MM = frame(MD, (-.25, 1, .1))                                  # the mouth in its forearm
into = lambda p: (p - MO) @ MM
def bulk(p):
    d = rope(p, PATH, R, .25, 6)
    for x, y, z, r in LUMP: d = smin(d, L(p - V(x, y, z)) - r, .30)
    d = smin(d, ell(p, at(MO - MD * .22), (.80, .70, .62)), .30)
    d = smin(d, ell(p, (-.44, 3.12, -.04), (.30, .36, .36)), .25); return smin(d, ell(p, (-3.55, .92, 2.25), (.92, .52, .72)), .30)
def flesh(p):
    d = bulk(p); near = np.abs(d) < .6
    if not near.any(): return d
    t, an = way(p); s = .085 * np.abs(np.sin(an * 4.5 + t * 17 + .8 * np.sin(t * 23))) ** .7 + .030 * np.sin(an * 13 - t * 40)
    return d - s * near + rough(p, .010, .25)
gape = lambda q, g=0.: ell(q, (0, 0, .30), (.62 + g, .34 + g, .85 + g))
B = ((-5.4, .15, -2.3), (.5, 5.8, 3.4))
own = lambda p: (lambda t, an: (t - .072 - .025 * np.sin(an * 3 + 1) - .02 * np.sin(an * 7)) * 6)(*way(p))                # as far as this it is still his skin
a.shape("flesh", lambda p: np.maximum(smax(flesh(p), -gape(into(p)), .06), -own(p)), *B, .040, fl, .42); a.shape("skin", lambda p: np.maximum(flesh(p), own(p)), *B, .034, fl, .45)
a.shape("gum", lambda p: np.maximum(np.abs(gape(into(p), .03)) - .030, bulk(p) - .03), MO - 1.3, MO + 1.3, .030, fl, .4)
a.shape("gum", lambda p: (lambda q: smax(np.maximum(np.abs(gape(q)) - .085, np.abs(flesh(p)) - .10), 9. * (q[..., 2] < -.1) - 1, .02))(into(p)), MO - 1.3, MO + 1.3, .028, fl, .4)
m = a.faces(fl)
for i in range(18):
    t = i * 2 * np.pi / 18 + .1; c = V(.60 * np.cos(t), .33 * np.sin(t), 0); z = next((z for z in np.linspace(1.2, -.3, 80) if bulk((MO + MM @ V(c[0], c[1], z))[None])[0] < 0), .2); b = MO + MM @ V(c[0], c[1], z - .02); l = .30 + .16 * ((i * 7) % 5) / 5; inw = V(-np.cos(t) * .55, -np.sin(t) * .8, .55); crystal(m, ("tooth", "tooth"), [b, b + MM @ unit(*inw) * l * .55, b + MM @ unit(*(inw - V(0, 0, .5))) * l], [.075, .055, 0], 5)
a.shape("tongue", lambda p: rope(into(p), [(0, -.10, -.40), (.05, -.14, .10), (.12, -.20, .55), (.30, -.62, .72)], [.22, .20, .16, .05], .03, 5), MO - 1.4, MO + 1.4, .030, "arm1", .4)
# ---- its hand: five fingers as thick as a man, with nails like ploughs -----------------------------------------------------
for i, (x, z, d, l, r) in enumerate(((-4.18, 2.45, (-.42, 0, 1), 1.45, .27), (-3.75, 2.62, (-.14, 0, 1), 1.70, .29), (-3.30, 2.62, (.14, 0, 1), 1.62, .28), (-2.92, 2.42, (.48, 0, 1), 1.30, .25), (-2.86, 1.85, (1.05, 0, .55), 1.15, .29))):
    d = unit(*d); b = V(x, .95, z); P = [b, b + d * l * .42 + V(0, .38, 0), b + d * l * .82 + V(0, -.12, 0), b + d * l * 1.02 + V(0, -.62, 0)]; w = a.limb([f"f{i}a", f"f{i}b"], "hand", [P[0], P[1], P[3]])
    a.shape("flesh", lambda p, P=P, r=r: least(rope(p, [at(c) for c in P], [r * 1.05, r, r * .82, r * .62], .05, 6), L(p - P[1]) - r * 1.16, L(p - P[2]) - r * .95) - .025 * np.abs(np.sin(p[..., 0] * 17 + p[..., 2] * 13)), *around(P, .55), .032, w, .42)
    n = a.faces(f"f{i}b"); crystal(n, ("nail", "nail_b"), [P[3] - d * .05 + V(0, .10, 0), P[3] + d * .20 + V(0, .02, 0), P[3] + d * .48 + V(0, -.34, 0)], [r * .62, r * .55, 0], 6)
# ---- eyes that it took ---------------------------------------------------------------------------------------------------------
def surface(c, d, f=bulk):
    """The place where a ray from outside meets the arm."""
    c, d = V(*c), unit(*d)
    for k in np.linspace(2.2, -.5, 270):
        if f((c + d * k)[None])[0] < 0: return c + d * k, d
for i, (c, d, r) in enumerate((((-2.05, 4.95, -.95), (.25, .55, 1), .30), ((-1.15, 4.55, -.80), (.15, .25, 1), .22), ((-3.60, 4.10, -.95), (-.25, .35, 1), .26), ((-4.30, 3.05, -.10), (-.35, .15, 1), .34), ((-4.45, 2.10, .70), (-.35, .30, 1), .20), ((-2.75, 4.10, -.95), (.35, -.10, 1), .17), ((-3.55, .95, 2.2), (-.1, 1, .35), .25))):
    b, d = surface(c, d); M = frame(d); C = b - d * r * .25; n = f"eye{i}"; a.bone(n, "hand" if i == 6 else "arm1" if i in (2, 3, 4) else "arm0", C); m = a.faces(n)
    with_ = lambda x, y, z: C + M @ V(x, y, z) * r; orb(m, "eye", C, r, 16)
    m.face("slit", *[with_(.13 * np.sin(t), .60 * np.cos(t), 1.03 - .22 * np.cos(t) ** 2) for t in np.linspace(0, 2 * np.pi, 13)[:-1]], out=d); m.tube("iris", [with_(.52 * np.sin(t), .52 * np.cos(t), .87) for t in np.linspace(0, 2 * np.pi, 21)], r * .055, 4)
    a.shape("lid", lambda p, C=C, M=M, r=r: (lambda q: smax(np.abs(L(q) - 1.10) - .13, .52 - np.abs(q[..., 1]) + .30 * q[..., 0] ** 2 - 9 * (q[..., 2] < 0), .06) * r)((p - C) @ M / r), C - r * 1.4, C + r * 1.4, r * .085, n, .4)
# ---- the skulls of the beasts, half sunk, and their horns ----------------------------------------------------------------------------
LOOK = ("skull", "slit", "socket", "tooth")
for name, kind, c, d, k, bone in (("skull0", "stag", (-1.40, 5.30, -.40), (.25, -.20, 1), .92, "arm0"), ("skull1", "stag", (-3.35, 4.72, -.62), (-.55, -.10, 1), .72, "arm1"), ("skull2", "hare", (-4.42, 2.72, .50), (-.9, -.25, .8), .62, "arm1"), ("skull3", "hare", (-1.55, 4.12, .30), (.45, -.25, 1), .66, "arm0")):
    o, M = beast(a, name, bone, kind, c, d, k, True, LOOK, .034); m = a.faces(name)
    for s in (-1, 1):
        if kind == "stag": m.tube("horn", smooth([o(s * .26, .26, -.05), o(s * .72, .52, -.25), o(s * .98, 1.02, -.20), o(s * .72, 1.48, .12)], 5), np.linspace(.135, .012, 16) * k, 7)
        else: m.tube("horn", smooth([o(s * .2, .30, -.05), o(s * .35, .75, -.30), o(s * .30, 1.10, -.75)], 4), np.linspace(.09, .008, 9) * k, 6)
# ---- spikes of bone along its back --------------------------------------------------------------------------------------------------
m = a.faces(fl)
for i, t in enumerate(np.linspace(.10, .82, 10)):
    p, d = along(PATH, t); out = unit(*(np.cross(d, V(.1, .1, 1.)) * 1.)); out = out if out @ V(-.6, .8, -.5) > 0 else -out; got = surface(p, out + V(0, 0, -.35))
    if got: b, e = got; l = .62 + .35 * ((i * 3) % 4) / 4; crystal(m, ("horn", "skull"), [b - e * .15, b + e * l * .5 + d * .05, b + e * l + d * .30], [.16, .10, 0], 6)
# ---- what is left of the steel city's plates: they burst and stay stuck in it, with their lights on --------------------------------------
def plate(t0, t1, a0, a1, off=.10):
    def f(p):
        d = bulk(p)
        if not (np.abs(d) < .5).any(): return np.maximum(np.abs(d - off) - .045, .3)
        t, an = way(p); u = (an - a0) % (2 * np.pi); jag = .004 * np.sin(an * 5); return most(.10 - gape(into(p), .12), np.abs(d - off) - .045, (t0 + jag - t) * 7, (t - t1 + jag) * 7, (u - (a1 - a0)) * .8 - 9 * (u > 5.8) * 0)
    return f
for i, (t0, t1, a0, w_) in enumerate(((.27, .36, 2.0, 3.0), (.38, .45, 1.6, 2.4), (.58, .66, 1.5, 3.9), (.68, .75, 1.1, 2.6), (.785, .825, .4, 4.6))):
    f = plate(t0, t1, a0, a0 + w_); a.shape("plate", f, *B, .042, fl, .35); g = plate((t0 + t1) / 2 - .0055, (t0 + t1) / 2 + .0055, a0 + .25, a0 + w_ - .25, .125); a.shape("light", g, *B, .026, fl, .35); a.shape("edge", plate(t1 - .013, t1, a0, a0 + w_, .125), *B, .030, fl, .35)
m = a.faces(fl)
for i in range(7):
    t0, t1 = .06 + .05 * i, .38 + .07 * i; side_ = unit(np.sin(i * 1.9) * .4, -.4 + .3 * np.cos(i * 2.3), 1 if i % 2 else -1); q = []
    for t in np.linspace(t0, t1, 7): p, d = along(PATH, t); g = surface(p, side_ + V(0, .5 * np.sin(t * 19 + i), 0)); q.append(g[0] + g[1] * (.06 + .16 * np.sin((t - t0) / (t1 - t0) * np.pi)) if g else p)
    m.tube("cable", smooth(q, 4), .050 if i % 3 else .075, 6)
# ---- roots that creep over his breast, his back and up his neck ---------------------------------------------------------------------------
roots = [[(-.50, 3.35, .30), (-.18, 3.28, .33), (.12, 3.02, .345), (.32, 2.78, .30)], [(-.50, 3.10, .36), (-.22, 2.92, .355), (.02, 2.66, .32), (.20, 2.38, .275)], [(-.42, 2.85, .34), (-.24, 2.62, .30), (-.12, 2.36, .285), (-.02, 2.16, .26)], [(-.45, 3.45, .10), (-.22, 3.42, .20), (-.13, 3.50, .17), (-.15, 3.68, .20)], [(-.45, 3.40, -.25), (-.05, 3.35, -.36), (.28, 3.10, -.36), (.42, 2.72, -.30)]]
a.shape("root", lambda p: least(*[rope(p, r, [.075, .042, .028, .007], .02, 6) for r in roots]) - .012 * np.sin(p[..., 0] * 40 + p[..., 1] * 31), (-.9, 1.9, -.7), (.7, 3.95, .75), .020, "breast", .45)
a.write()

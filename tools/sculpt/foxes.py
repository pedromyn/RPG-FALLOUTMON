"""Sculpts the two that trick you: Matreira, a fox whose seven tails are foxes too, and Miragem, a coyote on short legs with a moon in its mouth that is not the moon.
In metres, with the ground at 0. Writes godot/showcase/<name>.glb. Usage: python tools/sculpt/foxes.py matreira miragem
"""
import sys
from canids import *

def limbs(a, P, R, dark, h=.010, foot=(.075, .055, .11), part="fur", low="dark"):
    """Four legs. P: the lines of the fore and the hind leg on the left side."""
    for i, (p, r) in enumerate(zip(P, R)):
        for s in (1, -1):
            q = [V(c[0] * s, c[1], c[2]) for c in p]; n = f"limb_{2 * i + (s < 0)}"; a.bone(n, "body", q[0]); f = q[-1]
            leg = lambda x, q=q, r=r, f=f: smin(rope(x, [at(c) for c in q], list(r), .03, 6) - fur(turn_(x, q[0][0], q[0][2], .10), x[..., 1], .05, .12, .012) * ss(dark, dark + .15, x[..., 1]), smax(least(ell(x, at(f + V(0, foot[1] * .8, .03)), foot), *[ell(x, at(f + V(d * .042, foot[1] * .7, .105)), (.030, .042, .045)) for d in (-1, 0, 1)]), -x[..., 1], .008), .03)
            cut = lambda x: x[..., 1] - dark - .02 * np.sin(x[..., 0] * 90 + x[..., 2] * 70); B = around(q, .17); a.shape(part, lambda x, leg=leg: np.maximum(leg(x), -cut(x)), *B, h, n, .4); a.shape(low, lambda x, leg=leg: np.maximum(leg(x), cut(x)), *B, h, n, .4)

def matreira():
    a = Aspect("matreira"); a.bone("root", None, (0, 0, 0)); a.bone("body", "root", (0, .62, 0)); rng = np.random.default_rng(3)
    trunk = lambda p: smin(smin(smin(ell(p, (0, .66, .20), (.185, .215, .24)), ell(p, (0, .64, -.24), (.165, .185, .24)), .14), cap(p, (0, .72, .28), (0, .93, .43), .135, .115), .10), ell(sx(p), (.10, .56, -.30), (.09, .17, .14)), .06)
    hide = lambda p: trunk(p) - fur(turn_(p, 0, .15, .20), p[..., 1] + .3 * p[..., 2], .075, .14, .045) * ss(.05, .25, p[..., 2]) * ss(1.02, .90, p[..., 1]) - fur(turn_(p, 0, 0, .22), p[..., 1] - .5 * p[..., 2], .07, .12, .014)
    bib = lambda p: np.maximum(np.abs(p[..., 0]) - .10 * ss(.35, .75, p[..., 1]) - .012 * np.sin(p[..., 1] * 80), .16 - p[..., 2]); BX = ((-.36, .33, -.58), (.36, 1.12, .66)); a.shape("fur", lambda p: np.maximum(hide(p), -bib(p)), *BX, .0115, "body", .4); a.shape("cream", lambda p: np.maximum(hide(p), bib(p)), *BX, .0115, "body", .4)
    limbs(a, [[(.115, .60, .24), (.125, .34, .27), (.125, .02, .25)], [(.115, .58, -.30), (.135, .36, -.22), (.130, .20, -.37), (.130, .02, -.32)]], [[.095, .058, .046], [.115, .075, .046, .044]], .27)
    Head(a, "head", "body", (0, 1.04, .52), .285, axes(0, .10), long=.92, ear=1.05, wide=1.12, wool=1.2, h=.040).make(shut=True, teeth=False)
    T = [(-84, .74, .135), (-56, .88, .145), (-28, .98, .15), (0, 1.12, .16), (28, .98, .15), (56, .88, .145), (84, .74, .135)]; EY = ["eye_a", "eye_b", "eye_c", "eye_d", "eye_c", "eye_b", "eye_a"]
    for i, (g, l, k) in enumerate(T):
        t = np.radians(g); d = V(np.sin(t), np.cos(t), 0); o = V(0, .72, -.42); s = np.cross(d, V(0, 0, 1)); w = .08 * (-1) ** i; pts = [o, o + d * l * .28 + V(0, -.02, -.20), o + d * l * .60 + s * w + V(0, .02, -.26), o + d * l * .86 + s * w * .4 + V(0, .05, -.13), o + d * l + V(0, .08, .02)]
        names = [f"tail{i}_{j}" for j in range(3)]; brush(a, pts, [.045, .085, .115, .100, .062], names, tip=None, h=.0125, deep=.032); Head(a, f"face{i}", names[-1], pts[-1] + V(0, .02, .045), k * 1.12, axes(t * .28, .12 - .10 * np.cos(t), -t * .35), long=1.0, ear=.95, h=.058, wool=1.1).make(eye=(EY[i], "pupil"), slant=.35 + .12 * (i % 3), teeth=i % 2 == 1)
    a.write()

def miragem():
    a = Aspect("miragem"); a.bone("root", None, (0, 0, 0)); a.bone("body", "root", (0, .52, 0)); rng = np.random.default_rng(3)
    trunk = lambda p: smin(smin(smin(ell(p, (0, .52, .24), (.215, .225, .27)), ell(p, (0, .53, -.30), (.195, .200, .27)), .20), cap(p, (0, .60, .32), (0, .80, .50), .155, .13), .10), ell(sx(p), (.12, .45, -.33), (.10, .16, .15)), .06)
    hide = lambda p: trunk(p) - fur(turn_(p, 0, .15, .24), p[..., 1] + .5 * p[..., 2], .08, .16, .052) * ss(0, .25, p[..., 2]) - fur(turn_(p, 0, 0, .25), p[..., 1] - .4 * p[..., 2], .075, .13, .016)
    edge = lambda p: .55 + .040 * np.sin(p[..., 2] * 12 + 1) + .016 * np.sin(p[..., 2] * 40 + p[..., 0] * 22) - .05 * p[..., 2]; BX = ((-.36, .20, -.66), (.36, 1.02, .76)); a.shape("fur", lambda p: np.maximum(hide(p), p[..., 1] - edge(p)), *BX, .0115, "body", .4); a.shape("night", lambda p: np.maximum(hide(p), edge(p) - p[..., 1]), *BX, .0115, "body", .4); m = a.faces("body")
    for _ in range(90):
        s = rng.choice((-1, 1)); y, z = rng.uniform(.56, .80), rng.uniform(-.52, .40); x = next((x for x in np.linspace(.36, 0, 90) if hide(V(x * s, y, z)[None])[0] < 0), None)
        if x is not None and y > edge(V(x, y, z)) + .02: orb(m, "star", (x * s, y, z), rng.uniform(.004, .013), 6)
    limbs(a, [[(.140, .46, .28), (.150, .22, .31), (.150, .02, .29)], [(.140, .46, -.34), (.160, .24, -.27), (.155, .12, -.38), (.155, .02, -.35)]], [[.100, .072, .058], [.120, .085, .058, .055]], .17, low="haze")
    brush(a, [(0, .60, -.50), (0, .62, -.70), (.03, .78, -.92), (0, 1.00, -.96), (-.03, 1.18, -.84)], [.055, .105, .150, .125, .012], ["tail0", "tail1"], tip="night", h=.013, deep=.045, cut=.52)
    h = Head(a, "head", "body", (0, .90, .60), .30, axes(0, .12), long=1.12, ear=1.15, wide=1.05, wool=1.3, h=.038).make(); c = h.out((0, -.30, 1.20)); a.bone("moon", "head_jaw", c); m = a.faces("moon"); orb(m, "moon", c, .125, 24)
    for r_, t0 in ((.175, .4), (.215, -.5)): m.tube("ring", [V(*c) + V(r_ * np.sin(t), r_ * np.sin(t0) * np.cos(t), r_ * np.cos(t0) * np.cos(t)) for t in np.linspace(0, 2 * np.pi, 37)], .0055, 4)
    a.write()

for n in sys.argv[1:] or ("matreira", "miragem"): globals()[n]()

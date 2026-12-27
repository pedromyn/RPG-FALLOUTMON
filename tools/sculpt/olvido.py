"""Sculpts Olvido, the first being behind Alvor's door: the shape that forgetting took.
A grey giant as tall as a block of flats, bent as if a ceiling hung over it. It has no face, only the place where one was rubbed out, and more of it is gone every day: a shoulder, half of its breast. From the elbows down its arms are white paper, and what they touch becomes paper too.
In units of ten metres, with the ground at 0. Writes godot/showcase/olvido.glb. Usage: python tools/sculpt/olvido.py
"""
from grey import *

a = Aspect("olvido"); a.bone("root", None, (0, 0, 0)); rng = np.random.default_rng(3)
SP = [(0, 3.6, -.5), (0, 5.3, -.75), (0, 7.2, -.35), (0, 8.35, .75), (0, 8.75, 1.75)]; fl = a.limb(["hip", "belly", "chest", "neck"], "root", SP); a.bone("head", "neck", (0, 8.6, 1.7)); BITE = V(-2.15, 7.75, -.1)
def trunk(p):
    q = sx(p); d = smin(ell(p, (0, 6.7, -.40), (1.95, 1.55, 1.25)), ell(p, (0, 4.95, -.70), (1.18, 1.70, .88)), .7); d = smin(d, ell(p, (0, 3.6, -.45), (1.25, .80, .90)), .4)
    d = smin(d, ell(q, (1.75, 7.45, -.25), (1.05, .85, .90)), .45); d = smin(d, cap(p, (0, 7.6, .15), (0, 8.5, 1.35), .85, .50), .55); d = smax(d, -cap(q, (.25, 5.75, .62), (1.15, 5.35, .10), .10, .16), .35)      # the edge of its ribs
    return d - .035 * np.sin(p[..., 1] * 5 + np.sin(p[..., 0] * 2)) * ss(-.2, -1.2, p[..., 2])
f = lambda p: smax(trunk(p), .95 - L(p - BITE) + .07 * np.sin(p[..., 1] * 9) * np.sin(p[..., 2] * 8 + 1), .03)
gone = lambda p: np.minimum(np.maximum(torn(p, (.35, 6.55, .9), (1.05, 1.35, 1.6)), -.1 - p[..., 2]), L(p - BITE) - 1.10)
body(a, f, (-3.1, 2.5, -2.3), (3.1, 9.4, 2.3), fl, gone, (-.9, 1.6, 5.35, 7.75, 19)); head(a, (0, 8.70, 2.02), (0, 8.4, 1.3))
for q, s in (("l", 1), ("r", -1)):                     # arms longer than itself
    A = [(2.15, 7.55, -.15), (3.55, 4.75, -.35), (3.25, 1.75, 1.45)] if s > 0 else [(-2.15, 7.55, -.15), (-3.80, 5.15, .15), (-3.05, 2.55, 2.55)]; D = unit(*(V(*A[2]) - V(*A[1]))); d = unit(*(D * .4 + (V(.05, -1., .35) if s > 0 else V(-.10, -.45, 1.))))
    arm(a, [f"arm0_{q}", f"arm1_{q}", f"hand_{q}"], "chest", A, (.62, .40, .30), (d, (.25, .35, 1.) if s > 0 else (-.2, 1., .4), 1.42, .42, .78, .75), rng)
m = a.faces("chest")                                   # the shoulder that it has already forgotten, drawn again with a pencil
for r in (1.05, 1.22, 1.40):
    for ax in ((1, .2, .1), (.1, .3, 1), (-.2, 1, .2)): F = frame(ax); m.tube("line", [BITE + F @ V(np.sin(t) * r, np.cos(t) * r, .1 * np.sin(t * 3)) for t in np.linspace(r * 2, r * 2 + 4.6, 34)], np.concatenate([np.linspace(.004, .022, 17), np.linspace(.022, .004, 17)]), 4)
for q, s in (("l", 1), ("r", -1)): leg(a, [f"leg0_{q}", f"leg1_{q}", f"foot_{q}"], "hip", [(s * .85, 3.55, -.45), (s * 1.45, 1.95, .55), (s * 1.25, .35, -.35)], (.60, .36, .30), (s * .12, 0, 1.))
loose(a, 26, rng, 2.6, 5.4, .6, 9.6)
a.write()

"""Design for Binah: Faisca, the bolt. Its body is one stroke of lightning with sharp corners; only its head, its claws and the plates on its back are solid.
Writes godot/showcase/relampago.glb."""
from dragons import *
Z = [(7.4, 12.6, -8), (3.4, 10.0, -7), (6.6, 7.4, -6), (-.6, 6.2, -5.4), (3.6, 3.4, -4.4), (-4.4, 1.3, -3.4), (-1.9, 4.2, -1.8), (-3.6, 5.6, -1.4), (.3, 8.3, -.4), (.2, 7.9, 1.3)]
d = Dragon("relampago", Z, R=.60, head=(.2, 7.55, 2.2), pitch=.26, k=1.75, fine=1, seed=5, thick=(.10, .5, .9, 1, .9, .70)); m = d.a.faces(d.flow)
X = np.unique(np.concatenate([d.cum, np.linspace(0, d.LEN, 60)])); P = [d.pos(x) for x in X]; m.tube("bolt", P, [d.rad(x) * .78 for x in X], 8)
for i, c in enumerate(Z[1:-1]):                      # it branches at the corners
    c = V(*c); o = unit(*(c - (V(*Z[i]) + V(*Z[i + 2])) / 2))
    for j in range(3): e = unit(*(o + d.rng.uniform(-.6, .6, 3))); q = d.bolt(m, "bolt", c, c + e * d.rng.uniform(1.6, 3.4), 5, .30, .16, .0); d.bolt(m, "bolt", q[2], q[2] + unit(*(e + d.rng.uniform(-.8, .8, 3))) * 1.2, 3, .2, .08, 0)
x = .8                                               # plates that float round the light
while x < d.LEN - .5:
    near = min(abs(d.cum[1:-1] - x)); st = .62 * (.4 + .6 * d.rad(x) / d.R)
    if near > .42:
        for g in (-1.15, -.38, .38, 1.15): w = .34; q = [d.on(x + st * .40, g - w, .06), d.on(x + st * .40, g + w, .06), d.on(x - st * .1, g + w * 1.05, .14), d.on(x - st * .62, g, .24), d.on(x - st * .1, g - w * 1.05, .14)]; n = np.mean(q, 0) - d.pos(x); m.face("skin", *q, out=n); m.face("skin", *[c - n * .16 for c in q], out=-n); [m.face("edge", q[i], q[(i + 1) % 5], q[(i + 1) % 5] - n * .16, q[i] - n * .16, out=(q[i] + q[(i + 1) % 5]) / 2 - np.mean(q, 0)) for i in range(5)]
        p, t, u, l = d.frame(x); crystal(m, ("skin",), [p + u * d.rad(x) * 1.0, p + u * (d.rad(x) + .35) - t * .25, p + u * (d.rad(x) + .75) - t * .75], [.14, .12, 0], 4)
    x += st
d.leg("hind_l", .43, 1, (.9, -.1, .5), (.5, -1.0, .5), fire=("bolt",)); d.leg("fore_r", .76, -1, (-1.0, -.5, .7), (-.4, -.8, 1.0), look=(-.2, -.3, 1), fire=("bolt",)); d.leg("fore_l", .84, 1, (1.2, -.6, .7), (.8, -.6, 1.2), look=(.3, -.2, 1), fire=("bolt",))
d.head(horns="stag", under="skin", whisk="bolt", glowhorn=1.)
hm = d.a.faces("head")
for i in range(26): g = i / 26 * 2 * np.pi; v = V(np.sin(g), np.cos(g), 0); b = d.H((v[0] * .40, .05 + v[1] * .38, -.25)); d.bolt(hm, "bolt", b, V(*b) + d.W((v[0] * .8, v[1] * .7 + .1, -.8)) * d.k * d.rng.uniform(.9, 1.7), 6, .20, .10, 0)
d.current(); d.done()

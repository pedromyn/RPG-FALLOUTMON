"""Design for Binah: Nimbo, the one in the clouds. You never see all of it: wine-red loops that come out of a bank of storm clouds, and nobody knows how long it is.
Writes godot/showcase/nimbo.glb."""
from dragons import *
d = Dragon("nimbo", [(-11, 2.0, -5), (-9.6, 5.8, -5), (-7.0, 6.6, -4.6), (-5.4, 3.0, -4), (-3.6, 1.5, -3.8), (-1.6, 5.0, -4.4), (1.0, 8.4, -4.6), (4.0, 7.6, -4), (5.8, 3.6, -2.8), (4.6, 1.8, -.6), (1.8, 2.2, .2), (.2, 4.4, -.4), (-.2, 6.6, -.2), (0, 7.2, 1.0)], R=.66, head=(.1, 6.95, 2.2), pitch=.22, k=1.75, seed=4)
d.body(); d.crest(h=1.0, r=.16, gap=.24); d.tail()
d.leg("fore_r", .80, -1, (-1.1, -.4, .7), (-.6, -.8, 1.0), look=(-.2, -.3, 1)); d.leg("fore_l", .81, 1, (1.1, -.4, .8), (.7, -.7, 1.1), look=(.2, -.2, 1)); d.leg("hind_l", .46, 1, (.9, .3, .6), (.4, -.9, .7))
d.head(horns="swept", wh=1.1); d.mane(n=72, l_=1.5, r=.17)
rng = d.rng                                          # the clouds: heaps of balls, flat below
for i, (x, y, z, s) in enumerate(((-9.8, 2.2, -4.8, 1.5), (-4.6, 2.2, -3.6, 1.7), (5.4, 2.2, -1.4, 1.7), (1.6, 1.9, .4, 1.35), (-1.4, 1.5, -3.0, 1.5), (-7.2, 1.6, -3.0, 1.2), (8.0, 1.7, -3.2, 1.2))):
    B = [(x + rng.uniform(-1.5, 1.5) * s, y + abs(rng.normal(0, .35)) * s, z + rng.uniform(-.8, .8) * s, rng.uniform(.45, .85) * s) for _ in range(9)] + [(x, y + .3 * s, z, s)]; n = f"cloud{i}"; d.a.bone(n, "root", (x, y, z)); f = lambda p, B=B, y=y, s=s: smax(least(*[L(p - V(*b[:3])) - b[3] for b in B]), (y - .45 * s - p[..., 1]), .25)
    d.a.shape("cloud", f, *around([b[:3] for b in B], s * 1.05), .075, n, .3)
d.current(); d.done()

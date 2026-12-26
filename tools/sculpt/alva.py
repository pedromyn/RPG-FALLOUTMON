"""Design for Binah: Alva, the clear one. A white dragon with long blue hair that swims through the air round a pearl of lightning.
Writes godot/showcase/alva.glb."""
from dragons import *
d = Dragon("alva", [(-11, 5.2, -6), (-8.6, 3.4, -5), (-5.6, 4.0, -4.4), (-3.6, 6.6, -4), (-1.4, 9.4, -3.8), (2.0, 10.0, -3.4), (4.6, 7.8, -2.8), (4.4, 4.8, -1.6), (2.2, 3.1, -.4), (-.4, 3.4, .5), (-1.8, 5.2, .5), (-1.2, 6.9, .4), (-.2, 7.4, 1.3)], R=.54, head=(.1, 7.2, 2.5), pitch=.22, k=1.55, seed=8)
d.body(K=9, step=.30); d.crest(h=2.0, r=.17, gap=.20, side=.55, lie=1.6); d.tail(l_=4.2, r=.24, n=13)
d.leg("hind_r", .30, -1, (-.6, -.7, .4), (-.4, -1.0, -.4), look=(-.3, -.6, .4)); d.leg("hind_l", .33, 1, (.6, -.7, .2), (.3, -1.0, .3), look=(.3, -.6, .4)); d.leg("fore_r", .74, -1, (-.6, -.8, .6), (-.2, -.5, 1.0), look=(-.2, -.3, 1)); C = d.leg("fore_l", .72, 1, (.8, -.5, .9), (.7, .2, 1.2), look=(.2, .1, 1))
d.pearl("fore_l2", C + V(.1, 1.0, .35), .50); d.head(horns="stag", wh=1.25); d.mane(n=84, l_=2.3, r=.15, rise=.05, back=1.0, sag=.15, curl=.45); d.current(); d.done()

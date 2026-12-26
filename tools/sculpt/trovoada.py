"""Design for Binah: Trovoada, the storm. A dragon as dark as a thundercloud, with white hair and horns that end in light.
Writes godot/showcase/trovoada.glb."""
from dragons import *
d = Dragon("trovoada", [(-6.4, 8.6, -6), (-6.8, 5.6, -5.4), (-4.4, 3.0, -5.2), (-.6, 1.5, -5.0), (3.4, .95, -3.8), (4.9, .9, -1.2), (3.0, .95, .9), (-.6, 1.3, .9), (-3.2, 2.5, -.6), (-3.0, 4.7, -2.2), (-.6, 6.5, -2.6), (.7, 8.0, -1.5), (.3, 8.0, .2)], R=.62, head=(.1, 7.65, 1.5), pitch=.32, k=1.75)
d.body(); d.crest(h=1.15, r=.15, gap=.24); d.tail(l_=3.0, r=.19)
d.leg("hind_l", .40, 1, (.7, .1, .5), (.35, -.85, .55)); d.leg("hind_r", .30, -1, (.2, .3, -.9), (-.5, -1.2, -.3), look=(-.6, 0, -.8)); d.leg("fore_r", .735, -1, (-.95, -.5, .7), (-.3, -.9, 1.0), look=(-.2, -.3, 1)); C = d.leg("fore_l", .76, 1, (1.2, -.45, .9), (.9, -.5, 1.2), look=(.3, -.2, 1))
d.head(glowhorn=.42); d.mane(n=72, l_=1.7, r=.15); d.current(); d.done()

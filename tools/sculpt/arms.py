"""Sculpts two axes and three magic weapons for the hero. They bind to the hand like those in wardrobe.py.

Anchor axe: a ship's anchor with ground flukes. Fan axe: the blades of a ceiling fan.
Lantern staff: a crook with a street lantern. Weathervane: a brass cockerel over an arrow. Snow globe: on a sceptre, with a small house in it.
"""
from wardrobe import *

Y = 1.512
def turned(p, z0): return np.hypot(p[..., 0] - BX, p[..., 1] - Y), p[..., 2] - z0
def flat(p): return p[..., 0] - BX, p[..., 1] - Y, -p[..., 2]                              # across, thickness, along the weapon
def rod(p, a, b, r, wrap=0.): return cap(p, (BX, Y, -a), (BX, Y, -b), r) - wrap * np.sin(p[..., 2] * 220 + p[..., 0] * 90)
def ball(p, x, z, r, y=0.): return L(p - V(BX + x, Y + y, -z)) - r
def hoop(p, z, r, thick):
    q, h = turned(p, -z); return np.hypot(q - r, h) - thick
def poly(x, z, pts):
    """Distance to an outline drawn in x (across) and z (along)."""
    pts = np.float32(pts); d = np.full(x.shape, 9., np.float32); s = np.ones(x.shape, np.float32)
    for (ax, az), (bx, bz) in zip(pts, np.roll(pts, 1, 0)):
        ex, ez, wx, wz = bx - ax, bz - az, x - ax, z - az
        t = np.clip((wx * ex + wz * ez) / (ex * ex + ez * ez), 0, 1); d = np.minimum(d, np.hypot(wx - ex * t, wz - ez * t))
        a, b, c = z >= az, z < bz, ex * wz > ez * wx
        s = np.where((a & b & c) | (~a & ~b & ~c), -s, s)
    return s * d
def slab(s, y, thick, edge=0.): return np.maximum(s, np.abs(y) - (np.clip(.005 - s * edge, .005, thick) if edge else thick)) * .85

# ---- anchor axe --------------------------------------------------------
def crescent(x, z):
    """Both flukes: a moon whose horns point back to the hand, each ending in a barb."""
    d = np.maximum(np.hypot(x * .84, z - .64) - .335, .300 - np.hypot(x * .92, (z - .47) * .94)) * .9
    barb = poly(np.abs(x), z, [(.300, .610), (.425, .640), (.392, .470), (.352, .545)])
    return np.minimum(np.maximum(d, .56 - z), barb)
def anchor_blade(p):
    x, y, z = flat(p); return slab(crescent(x, z), y, .018, .30)
def anchor_edge(p):
    x, y, z = flat(p); c = crescent(x, z); s = np.maximum(c - .002, np.minimum(.306 - np.hypot(x * .84, z - .64), 9.)); s = np.maximum(s, .60 - z)
    return np.maximum(s, np.abs(y) - np.clip(.0045 - c * .30, .0045, .0135)) * .85
def anchor_shank(p):
    d = np.minimum(rod(p, -.30, .90, .0175), ball(p, 0, .985, .030)); d = smin(d, box(p, (BX, Y, -.90), (.034, .026, .055), .012), .02)
    d = np.minimum(d, cap(p, (BX - .150, Y, -.34), (BX + .150, Y, -.34), .0135))                             # the stock
    return np.minimum(d, np.minimum(ball(p, .155, .34, .024), ball(p, -.155, .34, .024)))
def anchor_rope(p):
    d = 9.
    for a, b in ((-.24, .13), (.40, .50)): d = np.minimum(d, np.maximum(turned(p, 0)[0] - .0225 - .004 * np.abs(np.sin(p[..., 2] * 130 + p[..., 0] * 30)), np.maximum(a + p[..., 2], -p[..., 2] - b)))
    return d * .8
def anchor_ring(p):
    x, y, z = flat(p); return np.hypot(np.hypot(x, z + .345) - .046, y) - .010
# ---- fan axe -----------------------------------------------------------
FZ = .60
def leaf(x, z, turn):
    c, s = np.cos(turn), np.sin(turn); u, v = c * x + s * (z - FZ), -s * x + c * (z - FZ)                    # u runs along the blade
    t = np.clip((u - .04) / .25, 0, 1); bow = .055 * t * t
    wide = .030 + .055 * np.sin(np.pi * np.clip(t * .82 + .08, 0, 1))
    return np.maximum(np.abs(v - bow) - wide, np.maximum(.03 - u, np.hypot(u, v) - .30)) * .85, u, v
TURNS = (0., 2.0944, 4.1888)
def fan_blades(p):
    x, y, z = flat(p); d = 9.
    for t in TURNS:
        s, u, v = leaf(x, z, t); d = np.minimum(d, slab(s, y - v * .16, .0095, .22))
    return d
def fan_stripe(p):
    x, y, z = flat(p); d = 9.
    for t in TURNS:
        s, u, v = leaf(x, z, t); d = np.minimum(d, np.maximum(np.maximum(s + .008, np.abs(u - .235) - .014), np.abs(y - v * .16) - .0112))
    return d
def fan_hub(p):
    x, y, z = flat(p); r = np.hypot(x, z - FZ)
    d = smax(r - .062, np.abs(y) - .026, .012); d = np.minimum(d, smax(r - .030, np.abs(y) - .040, .010))
    for t in TURNS: d = np.minimum(d, np.hypot(np.hypot(x - .085 * np.cos(t), z - FZ - .085 * np.sin(t)), np.maximum(np.abs(y - .010) - .004, 0)) - .008)
    return d
def fan_grip(p):
    d = np.minimum(rod(p, -.20, .56, .0150), ball(p, 0, -.205, .024))
    return np.minimum(d, np.maximum(turned(p, 0)[0] - .0200 - .003 * np.abs(np.sin(p[..., 2] * 120)), np.abs(p[..., 2]) - .13))
def fan_chain(p):
    d = 9.                                                                                    # the pull chain, with its knob
    for k in range(7): d = np.minimum(d, ball(p, .006 * np.sin(k * 2.), -.235 - .020 * k, .0085))
    return np.minimum(d, cap(p, (BX, Y, .375), (BX, Y, .405), .012, .018))
# ---- lantern staff -----------------------------------------------------
LX, LZ = .135, .72                                                                            # the lantern hangs from the crook
def lantern_staff(p):
    x, y, z = flat(p); z0 = .84; d = np.minimum(cap(p, (BX, Y, .50), (BX, Y, -z0), .0170, .0150), 9.)
    d = d - .003 * np.sin(p[..., 2] * 21 + 1.) * (p[..., 2] > -.8)                              # grown, not turned
    ang = np.arctan2(z - z0, x - .0775); arc = np.hypot(np.hypot(x - .0775, z - z0) - .0775, y) - .0145
    d = np.minimum(d, np.maximum(arc, -(z - z0)))                                               # the bow
    d = np.minimum(d, cap(p, (BX + .155, Y, -z0), (BX + .150, Y, -z0 + .030), .0140, .010))
    d = smin(d, cap(p, (BX, Y, -.60), (BX - .052, Y + .012, -.70), .011, .005), .012)           # a twig
    return np.minimum(d, ball(p, 0, -.50, .024))
def drum(p, x0):
    return np.hypot(p[..., 0] - BX - x0, p[..., 1] - Y), -p[..., 2]
def lantern_iron(p):
    r, z = drum(p, LX + .012); mid = LZ - .02
    d = np.maximum(r - np.clip((mid + .098 - z) * 1.3, 0, .074), np.maximum(mid + .046 - z, z - mid - .100))    # roof
    d = np.minimum(d, smax(r - .060, np.abs(z - mid + .066) - .012, .006))                       # foot
    a = np.arctan2(p[..., 1] - Y, p[..., 0] - BX - LX - .012); k = np.round(a / (np.pi / 2)) * np.pi / 2
    bar = np.hypot(r * np.cos(a - k) - .053, r * np.sin(a - k)) - .0055
    d = np.minimum(d, np.maximum(bar, np.abs(z - mid) - .062))
    return np.minimum(d, np.hypot(np.hypot(p[..., 0] - BX - LX - .012, z - mid - .108) - .013, p[..., 1] - Y) - .0045)
def lantern_glow(p):
    r, z = drum(p, LX + .012); return np.hypot(r, (z - LZ + .024) * .78) - .040
def lantern_leaf(p):
    d = 9.
    for z, a in ((.58, .5), (.64, 2.6), (.30, 4.0), (.24, 1.2)):                                 # ivy round the wood
        q = p - V(BX + .030 * np.cos(a), Y + .030 * np.sin(a), -z); d = np.minimum(d, ell(q, (0, 0, 0), (.021, .012, .017)))
    r, h = turned(p, 0); w = np.arctan2(p[..., 1] - Y, p[..., 0] - BX) - h * 26
    return np.minimum(d, np.maximum(np.hypot(r - .0185, (np.mod(w + np.pi, 2 * np.pi) - np.pi) * .018) - .0055, np.maximum(-h - .68, h + .20)) * .7)
# ---- weathervane -------------------------------------------------------
COCK = [(-.150, .800), (-.185, .870), (-.180, .945), (-.135, .975), (-.095, .945), (-.080, .890), (-.040, .868), (.010, .885), (.040, .930), (.045, .985), (.075, 1.010), (.108, .992), (.112, .966), (.142, .950), (.110, .938),
    (.104, .880), (.085, .815), (.040, .775), (.016, .765), (.012, .730), (-.012, .730), (-.016, .765), (-.060, .778), (-.105, .835), (-.125, .820)]
def vane_cock(p):
    x, y, z = flat(p); s = poly(x, z, COCK) - .006; s = np.maximum(s, -(np.hypot(x - .080, z - .972) - .0075))
    return slab(s, y, .0125, .5)
def vane_comb(p):
    x, y, z = flat(p); d = 9.
    for a, b, r in ((.048, 1.020, .017), (.074, 1.034, .019), (.099, 1.018, .015), (.118, .930, .013)): d = np.minimum(d, np.hypot(x - a, z - b) - r)
    return np.maximum(d, np.abs(y) - .0105)
def vane_arrow(p):
    x, y, z = flat(p); z = z - .665
    s = np.minimum(np.maximum(np.abs(z) - .009, np.abs(x) - .17), poly(x, z, [(.150, -.050), (.150, .050), (.245, 0)]))
    s = np.minimum(s, poly(x, z, [(-.140, 0), (-.175, .045), (-.240, .045), (-.205, 0), (-.240, -.045), (-.175, -.045)]))
    return slab(s, y, .0105)
def vane_rod(p):
    d = np.minimum(rod(p, -.34, .76, .0140), ball(p, 0, -.345, .022)); d = np.minimum(d, ball(p, 0, .72, .022))
    return np.minimum(d, np.maximum(turned(p, 0)[0] - .0195 - .0025 * np.abs(np.sin(p[..., 2] * 120)), np.abs(p[..., 2]) - .12))
def vane_coil(p):
    r, h = turned(p, 0); w = np.arctan2(p[..., 1] - Y, p[..., 0] - BX) - h * 150
    return np.maximum(np.hypot(r - .026, (np.mod(w + np.pi, 2 * np.pi) - np.pi) * .0066) - .0055, np.maximum(-h - .60, h + .42)) * .6
def vane_glow(p): return np.minimum(ball(p, 0, .39, .034), ball(p, 0, .625, .020))
# ---- snow globe --------------------------------------------------------
GZ = .56
def grown(f, k=1.35):
    """The same shape k times as large, from the end of the rod on."""
    c = V(BX, Y, -.37); return lambda p: f(c + (p - c) / k) * k
def globe_brass(p):
    r, h = turned(p, 0); z = -h
    d = np.minimum(smax(r - .066, np.abs(z - .447) - .013, .008), smax(r - .030 - (z - .36) * .36, np.abs(z - .400) - .042, .008))
    a = np.arctan2(p[..., 1] - Y, p[..., 0] - BX); k = np.round(a / (np.pi / 2) - .5) * np.pi / 2 + np.pi / 4           # four claws
    u, v = r * np.cos(a - k), r * np.sin(a - k)
    claw = np.maximum(np.hypot(np.hypot(u, z - GZ) - .118, v) - .0085 + np.clip(z - GZ, 0, .1) * .06, z - GZ - .035)
    return np.minimum(d, np.maximum(claw, .44 - z)) * .9
def globe_rod(p):
    d = np.minimum(rod(p, -.26, .37, .0160), ball(p, 0, -.265, .026)); r, h = turned(p, 0)
    return np.minimum(d, np.maximum(r - .0205 - .003 * np.abs(np.sin(h * 110)), np.abs(h) - .13))
def globe_glass(p): return ball(p, 0, GZ, .106)
def globe_snow(p):
    x, y, z = flat(p); d = np.maximum(ball(p, 0, GZ, .097), z - GZ + .038 - .008 * np.sin(x * 40) - .006 * np.cos(y * 50))
    roof = np.maximum(np.maximum(np.abs(x) * .75 + (z - GZ - .052) * .66, -(np.abs(x) * .75 + (z - GZ - .030) * .66)), np.abs(y) - .036)
    for a, b, c in ((.06, .03, .03), (-.055, .04, .045), (.045, -.05, .05), (-.05, -.045, .015), (.01, .065, .055), (.07, -.01, .0)): d = np.minimum(d, ball(p, a, GZ + c, .0055, b))
    return np.minimum(d, np.maximum(roof, ball(p, 0, GZ, .095)))
def globe_house(p):
    x, y, z = flat(p); d = np.maximum(np.maximum(np.abs(x) - .030, np.abs(y) - .028), np.maximum(GZ - .05 - z, np.abs(x) * .75 + (z - GZ - .032) * .66))
    return np.minimum(d, box(p, (BX + .016, Y, -GZ - .040), (.006, .006, .018), .002))
def globe_light(p): return np.minimum(box(p, (BX, Y + .028, -GZ + .012), (.010, .003, .011), .001), np.minimum(box(p, (BX, Y - .028, -GZ + .012), (.010, .003, .011), .001), box(p, (BX + .030, Y, -GZ + .012), (.003, .010, .011), .001)))

if __name__ == "__main__":
    pole = lambda a, b, w=.045: ((BX - w, Y - w, -b), (BX + w, Y + w, -a))
    at = lambda x0, x1, y, z0, z1: ((BX + x0, Y - y, -z1), (BX + x1, Y + y, -z0))
    P = {
        "anchor_blade": (anchor_blade, *at(-.45, .45, .035, .44, 1.0), .0045), "anchor_edge": (anchor_edge, *at(-.45, .45, .03, .44, 1.0), .004), "anchor_shank": (anchor_shank, *at(-.19, .19, .05, -.33, 1.04), .005), "anchor_rope": (anchor_rope, *pole(-.26, .52), .004), "anchor_ring": (anchor_ring, *at(-.07, .07, .02, -.42, -.28), .0035),
        "fan_blades": (fan_blades, *at(-.33, .33, .07, FZ - .33, FZ + .33), .0035), "fan_stripe": (fan_stripe, *at(-.33, .33, .07, FZ - .33, FZ + .33), .004), "fan_hub": (fan_hub, *at(-.11, .11, .05, FZ - .11, FZ + .11), .004), "fan_grip": (fan_grip, *pole(-.24, .60), .0045), "fan_chain": (fan_chain, *pole(-.44, -.21, .03), .003),
        "lantern_staff": (lantern_staff, *at(-.08, .19, .045, -.54, .96), .0045), "lantern_iron": (lantern_iron, *at(LX - .08, LX + .10, .09, LZ - .12, LZ + .12), .0035), "lantern_glow": (lantern_glow, *at(LX - .05, LX + .07, .06, LZ - .09, LZ + .05), .005), "lantern_leaf": (lantern_leaf, *at(-.07, .07, .07, .18, .71), .0035),
        "vane_cock": (vane_cock, *at(-.21, .17, .025, .71, 1.03), .0035), "vane_comb": (vane_comb, *at(.02, .15, .02, .90, 1.07), .003), "vane_arrow": (vane_arrow, *at(-.26, .26, .02, .60, .73), .0035), "vane_rod": (vane_rod, *pole(-.38, .78), .0045), "vane_coil": (vane_coil, *pole(.40, .62), .003), "vane_glow": (vane_glow, *pole(.34, .66), .0045),
        "globe_brass": (grown(globe_brass), *at(-.19, .19, .19, .32, .71), .005), "globe_rod": (globe_rod, *pole(-.30, .39), .0045), "globe_snow": (grown(globe_snow), *at(-.15, .15, .15, .46, .77), .0042), "globe_house": (grown(globe_house), *at(-.07, .07, .06, .53, .75), .0035), "globe_light": (grown(globe_light), *at(-.06, .06, .06, .57, .66), .0027), "globe_glass": (grown(globe_glass), *at(-.16, .16, .16, .46, .78), .009)}
    write_glb(OUT / "arms.glb", "Weapons", {n: thin(a[0], mesh(*a), .4) for n, a in P.items()}, WEAR, wear)

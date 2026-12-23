"""Sculpts the eight weapons of Act 2, two for each city. They bind to the hands like those in arms.py; those worn on the left are mirrored.

Salvador: a berimbau that is a bow, and a pair of machetes with tiled blades. Istanbul: a harbour chain with a buoy and a grapnel, and a sabre with a tea tray for a shield.
Las Vegas: a roulette wheel that saws, and a greatsword cut from a neon sign. Svalbard: a scythe of ice on a wool-wrapped shaft, and two iron stoves worn as gauntlets.
Run it to write all, or name the weapons to look at: python tools/sculpt/arms_act2.py bow saw (writes only those).
"""
import sys
from multiprocessing import Pool
from arms import *

# Shapes below are written in the weapon's own space: x across, y thickness, z along it, with the hand at zero.
def tube(p, r, c, dc):
    """Round the curve x = c(z)."""
    return np.hypot((p[..., 0] - c) / np.sqrt(1 + dc * dc), p[..., 1]) - r
def pin(p, x, y, z, r): return np.sqrt((p[..., 0] - x) ** 2 + (p[..., 1] - y) ** 2 + (p[..., 2] - z) ** 2) - r
def band(z, a, b): return np.maximum(a - z, z - b)
def plate(s, y, half, edge=.3, thin_=.003): return np.maximum(s, np.abs(y) - np.clip(thin_ - s * edge, thin_, half)) * .85
def wrap(p, a, b, r, k=130, deep=.003):
    return np.maximum(np.hypot(p[..., 0], p[..., 1]) - r - deep * np.abs(np.sin(p[..., 2] * k + np.arctan2(p[..., 1], p[..., 0]) * .5)), band(p[..., 2], a, b)) * .8
def xyz(p): return p[..., 0], p[..., 1], p[..., 2]

# ---- berimbau, a bow ---------------------------------------------------
def bend_(z): return .02 - .36 * (z / .82) ** 2
def slope(z): return -.72 * z / .82 ** 2
def bow_stave(p):
    x, y, z = xyz(p); d = tube(p, .0215 - .006 * np.abs(z) / .82, bend_(z), slope(z)) + .0015 * np.sin(z * 60)
    d = np.maximum(d, np.abs(z) - .84)
    return smin(d, np.maximum(tube(p, .026, bend_(z), slope(z)), np.abs(z) - .10), .01)
def bow_rings(p):
    x, y, z = xyz(p); d = 9.
    for a in (-.78, -.72, -.20, .20, .27, .52, .72, .78): d = np.minimum(d, np.maximum(tube(p, .0265 - .004 * np.abs(z) / .82, bend_(z), slope(z)), np.abs(z - a) - .014))
    return d
def bow_cloth(p):
    x, y, z = xyz(p); return np.maximum(tube(p, .0285 + .002 * np.abs(np.sin(z * 150)), bend_(z), slope(z)), np.abs(z) - .075) * .8
def bow_string(p): return cap(p, (bend_(.80), 0, -.80), (bend_(.80), 0, .80), .0048)
GX = .080; GZ_ = -.44
def bow_gourd(p):
    x, y, z = xyz(p); q = np.stack([(x - GX) * .92, y, z - GZ_], -1); r = L(q)
    return np.maximum(smin(np.abs(r - .134) - .006, pin(p, GX - .140, 0, GZ_, .02), .02), x - GX - .082)
def bow_mark(p):
    x, y, z = xyz(p); r = L(np.stack([(x - GX) * .92, y, z - GZ_], -1)); a = np.arctan2(y, z - GZ_)
    zig = np.abs(x - GX - .012 - .016 * (np.abs(((a * 5 / np.pi) % 2) - 1) * 2 - 1)) - .0065
    return np.maximum(np.minimum(zig, np.abs(np.abs(x - GX - .012) - .036) - .004), np.abs(r - .1405) - .0035) * .7
def bow_vine(p):
    x, y, z = xyz(p); c = bend_(z); u = (x - c) / np.sqrt(1 + slope(z) ** 2); w = np.arctan2(y, u) - z * 24
    return np.maximum(np.hypot(np.hypot(u, y) - .025, (np.mod(w + np.pi, 2 * np.pi) - np.pi) * .021) - .0052, band(z, .28, .70)) * .7
def bow_leaf(p):
    d = 9.
    for z, s, k in ((.33, 1, .9), (.40, -1, 1.1), (.47, 1, 1.2), (.56, -1, 1.), (.64, 1, 1.25), (-.31, 1, 1.1), (-.565, 1, 1.)):
        a = np.array((bend_(z), .012 * s, z)); b = a + np.array((.052 * s, .026, .040)) * k
        q = p - a.astype(np.float32); ax = (b - a) / np.linalg.norm(b - a); t = q @ ax.astype(np.float32); side = np.sqrt(np.maximum(L(q) ** 2 - t * t, 0))
        n = np.cross(ax, (0, 1, 0)); n /= np.linalg.norm(n); up = np.cross(n, ax).astype(np.float32); h = q @ up
        l = np.linalg.norm(b - a); wide = .023 * k * np.sin(np.pi * np.clip(t / l, 0, 1)) ** .8
        d = np.minimum(d, np.maximum(np.maximum(np.abs(q @ n.astype(np.float32)) - wide, np.abs(h) - .0045), np.maximum(-t, t - l)) * .75)
    return d
FLOWERS = ((.735, 1.0, .040), (.600, -1., .030), (-.330, 1., .032))
def flower(p, z0, s, size):
    c = V(bend_(z0) + .030 * s, .016, z0); q = p - c; a = np.arctan2(q[..., 2], q[..., 0]); r = np.hypot(q[..., 0], q[..., 2])
    return q, a, r, size
def bow_petal(p):
    d = 9.
    for f in FLOWERS:
        q, a, r, k = flower(p, *f); d = np.minimum(d, np.maximum(r - k * (.62 + .42 * np.abs(np.cos(a * 2.5))), np.abs(q[..., 1] - .006 - 6 * r * r) - .0055) * .6)
    return d
def bow_heart(p):
    d = 9.
    for f in FLOWERS:
        q, a, r, k = flower(p, *f); d = np.minimum(d, L(q - V(0, .012, 0)) - k * .27)
    return d
# The arrow lies along z too; the hand holds its end.
def arrow_wood(p): return cap(p, (0, 0, -.02), (0, 0, .72), .0062)
def arrow_bud(p):
    x, y, z = xyz(p); t = np.clip((z - .70) / .13, 0, 1); a = np.arctan2(y, x)
    return np.maximum(np.hypot(x, y) - .026 * np.sin(np.pi * t ** .7) * (1 + .22 * np.cos(a * 4 + z * 22)), band(z, .70, .83)) * .6
def arrow_feather(p):
    x, y, z = xyz(p); a = np.arctan2(y, x); k = np.round(a / 2.0944) * 2.0944; u, v = np.hypot(x, y) * np.cos(a - k), np.hypot(x, y) * np.sin(a - k)
    return np.maximum(np.maximum(np.abs(v) - .0028, u - .034 * np.clip((.15 - z) / .05, 0, 1)), band(z, .015, .15)) * .7

# ---- twin machetes -----------------------------------------------------
KNIFE = [(-.030, .10), (.028, .10), (.036, .26), (.054, .44), (.078, .58), (.070, .655), (.030, .725), (-.012, .700), (-.030, .60), (-.036, .40)]
def knife_shape(x, z): return poly(x, z, KNIFE) - .004
def knife_steel(p):
    x, y, z = xyz(p); return plate(knife_shape(x, z), y, .0085, .35)
def knife_inset(x, z): return np.maximum(np.maximum(knife_shape(x + .012, z), band(z, .135, .600)), x - .018 - .035 * np.clip((z - .35) / .25, 0, 1))
def knife_tile(p):
    x, y, z = xyz(p); return np.maximum(knife_inset(x, z) + .008, np.abs(y) - .0098) * .85
def knife_mark(p):
    """Blue drawings on the white tiles: a square turned on its tip with a flower of four leaves in it."""
    x, y, z = xyz(p); s = .056; w = (z - .135) % s - s / 2; u = x + .006 - .012 * np.clip((z - .35) / .25, 0, 1)
    a = np.arctan2(w, u); r = np.hypot(u, w)
    d = np.minimum(np.abs(np.abs(u) + np.abs(w) - .0235) - .0028, r - .0155 * np.abs(np.cos(2 * a)) - .001); d = np.minimum(d, s / 2 - np.abs(w) - .0016)
    return np.maximum(np.maximum(d, knife_inset(x, z) + .0095), np.abs(y) - .0112) * .6
def knife_brass(p):
    x, y, z = xyz(p); d = box(p, (0, 0, .100), (.050, .020, .012), .007); d = np.minimum(d, pin(p, .052, 0, .100, .017)); d = np.minimum(d, pin(p, -.052, 0, .100, .017))
    return np.minimum(d, np.maximum(np.hypot(np.hypot(x, z + .150) - .020, y) - .0065, -9.))
def knife_grip(p):
    x, y, z = xyz(p); return np.minimum(np.maximum(np.hypot(x, y * 1.15) - .0205 + .0018 * np.cos(z * 170), band(z, -.125, .09)), pin(p, 0, 0, -.122, .024))
def ribbon(p, k, side, l, turn):
    x, y, z = xyz(p); t = np.clip((-.165 - z) / l, 0, 1); c = side * t + .020 * np.sin(t * 8 + turn) * t; h = .022 * np.sin(t * 6 + turn * 2) * t + k * .004
    ends = np.maximum(-.165 - l - z - np.abs(x - c) * .9 + .0, z + .163)
    return np.maximum(np.maximum(np.abs(x - c) - .0105, np.abs(y - h) - .0030), ends) * .7
def knife_ribbon_a(p): return ribbon(p, -1, -.095, .27, 0.)
def knife_ribbon_b(p): return ribbon(p, 0, .010, .32, 1.6)
def knife_ribbon_c(p): return ribbon(p, 1, .100, .25, 3.1)

# ---- harbour chain -----------------------------------------------------
def chain_grip(p):
    d = np.minimum(wrap(p, -.13, .13, .021), cap(p, (0, 0, -.15), (0, 0, .17), .0150)); return d
def chain_iron(p):
    x, y, z = xyz(p); d = np.minimum(np.maximum(np.hypot(x, y) - .031, np.abs(z + .150) - .016), np.maximum(np.hypot(x, y) - .031, np.abs(z - .150) - .016))
    d = np.minimum(d, cap(p, (-.075, 0, -.150), (.075, 0, -.150), .0125)); d = np.minimum(d, np.minimum(pin(p, .078, 0, -.150, .019), pin(p, -.078, 0, -.150, .019)))
    return np.minimum(d, np.hypot(np.hypot(x, z - .195) - .026, y) - .0085)
def chain_link(p):
    """One link, 0.12 long, around zero."""
    x, y, z = xyz(p); q = np.maximum(np.abs(z) - .030, 0); return np.hypot(np.hypot(x, q) - .0265, y) - .0095
def chain_buoy(p):
    x, y, z = xyz(p); return smax(ell(p, (0, 0, .165), (.105, .105, .130)), band(z, .040, .285), .012)
def chain_stripe(p):
    x, y, z = xyz(p); return np.maximum(ell(p, (0, 0, .165), (.1085, .1085, .1335)), np.abs(z - .165) - .030)
def chain_hook(p):
    """The iron at the end: an eye, a band at each end of the buoy, and four claws that curl back."""
    x, y, z = xyz(p); r = np.hypot(x, y); d = np.hypot(np.hypot(x, z - .008) - .024, y) - .0085
    d = np.minimum(d, np.maximum(r - .058, np.abs(z - .044) - .012)); d = np.minimum(d, np.maximum(r - .058, np.abs(z - .290) - .013)); d = np.minimum(d, cap(p, (0, 0, .29), (0, 0, .385), .021))
    a = np.arctan2(y, x); k = np.round(a / (np.pi / 2) - .5) * np.pi / 2 + np.pi / 4; u, v = r * np.cos(a - k), r * np.sin(a - k)
    arc = np.maximum(np.hypot(np.hypot(u - .098, z - .300) - .098, v) - .0150, .290 - z); d = smin(d, arc, .01)          # from the shank out and back
    tip = np.maximum(np.hypot(u - .196, v) - np.clip((z - .195) * .27, 0, .030), band(z, .195, .305))
    return np.minimum(d, tip * .9) * .9
def chain_gold(p):
    x, y, z = xyz(p); r = np.hypot(x, y); d = np.minimum(np.maximum(np.abs(r - .100) - .0085, np.abs(z - .120) - .0055), np.maximum(np.abs(r - .100) - .0085, np.abs(z - .210) - .0055))
    return np.minimum(d, pin(p, 0, 0, .392, .026))

# ---- sabre and tea tray ------------------------------------------------
def sab_c(z): return .30 * np.clip(z - .10, 0, 1) ** 2 - .035 * np.clip(z - .02, 0, 1)
def sabre_shape(x, z):
    t = np.clip((z - .10) / .76, 0, 1); w = .024 + .020 * smooth(t, .60, .80) * (1 - smooth(t, .86, 1.)) - .022 * smooth(t, .84, 1.); dc = .6 * np.clip(z - .10, 0, 1)
    return np.maximum((np.abs(x - sab_c(z)) - w) / np.sqrt(1 + dc * dc), band(z, .06, .872))
def smooth(t, a, b): u = np.clip((t - a) / (b - a), 0, 1); return u * u * (3 - 2 * u)
def kilij_steel(p):
    x, y, z = xyz(p); s = sabre_shape(x, z); g = np.maximum(np.abs(x - sab_c(z) + .006) - .0045, band(z, .14, .60))
    return np.maximum(plate(s, y, .0085, .5), -np.maximum(g, .0058 - np.abs(y)))
def kilij_gold(p):
    x, y, z = xyz(p); d = smin(cap(p, (-.075, 0, .078), (.075, 0, .078), .0105), ell(p, (0, 0, .080), (.024, .022, .044)), .012)
    for s in (-1, 1):                                                                         # tulips at the ends of the guard
        q = np.stack([(x - s * .092) * s, y, z - .078], -1); t = np.clip((q[..., 0] + .022) / .052, 0, 1)
        d = np.minimum(d, np.maximum(np.hypot(np.abs(q[..., 2]) - .010 * t, y) - .017 * np.sin(np.pi * t ** .8) - .001, np.abs(q[..., 0] - .004) - .027) * .7)
    return np.minimum(d, pin(p, .034, 0, -.128, .021))
def kilij_grip(p):
    x, y, z = xyz(p); c = .034 * smooth(-z, .05, .13); return np.maximum(np.hypot(x - c, y * 1.1) - .0175 - .0025 * np.abs(np.sin(z * 110)), band(z, -.135, .06)) * .8
TX, TY = -.055, .066                                                                          # the tray sits on the back of the hand
def tray(p):
    x, y, z = xyz(p); x = x - TX; return np.hypot(x, z), np.arctan2(z, x), y - TY
R_ = .315
def tray_dish(p):
    r, a, h = tray(p); c = .018 * np.clip(1 - (r / R_) ** 2, 0, 1)
    return np.maximum(np.abs(h - c + .0008 * np.cos(r * 210)) - .0060, r - R_) * .85
def tray_rim(p):
    r, a, h = tray(p); d = np.hypot(r - R_ - .009 * np.cos(a * 24), h + .004) - .0135; d = np.minimum(d, np.hypot(r - .215, h - .0115) - .0055)
    return np.minimum(d, np.hypot(r - .092, h - .019) - .0065) * .8
def petals(r, a, n, r0, r1, w):
    k = np.round(a / (2 * np.pi / n)) * 2 * np.pi / n; u, v = r * np.cos(a - k), r * np.abs(np.sin(a - k)); t = np.clip((u - r0) / (r1 - r0), 0, 1)
    return np.maximum(v - w * np.clip(np.sin(np.pi * t ** .75), 0, 1) ** .8, np.maximum(r0 - u, u - r1)), t, v
def tray_blue(p):
    r, a, h = tray(p); c = .018 * np.clip(1 - (r / R_) ** 2, 0, 1); s, _, _ = petals(r, a, 8, .100, .208, .030); s = np.minimum(s, petals(r, a + np.pi / 16, 16, .226, .298, .019)[0])
    return np.maximum(s, np.abs(h - c - .004) - .0050) * .7
def tray_red(p):
    r, a, h = tray(p); c = .018 * np.clip(1 - (r / R_) ** 2, 0, 1); s, _, _ = petals(r, a, 8, .120, .180, .013); s = np.minimum(s, petals(r, a + np.pi / 8, 8, .150, .206, .012)[0])
    return np.maximum(s, np.abs(h - c - .004) - .0066) * .7
def tray_boss(p):
    """An upturned tea glass holder with its little tulip knob."""
    r, a, h = tray(p); d = smax(r - .070 + .30 * np.clip(h - .02, 0, .06), h - .052, .014); d = np.maximum(d, -h); d = smin(d, np.hypot(r, h - .066) - .019, .012)
    return d - .0014 * np.cos(a * 16) * (r > .03)
def tray_strap(p):
    x, y, z = xyz(p); d = box(p, (-.01, .052, 0), (.022, .012, .090), .008)
    return np.minimum(d, np.maximum(np.abs(np.hypot((y - .012) * 1.0, z) - .058) - .006, np.maximum(np.abs(x + .150) - .024, -.075 + y * 0 - 9)))

# ---- roulette saw ------------------------------------------------------
SZ, SR = .80, .300
def wheel(p):
    x, y, z = xyz(p); return np.hypot(x, z - SZ), np.arctan2(z - SZ, x), y
SLOTS = 24
def slot(a): return np.floor((a / (2 * np.pi) % 1) * SLOTS).astype(int)
def saw_teeth(p):
    r, a, y = wheel(p); t = (a / (2 * np.pi) * 24) % 1; return np.maximum(np.maximum(r - SR - .036 * t, .235 - r), np.abs(y) - np.clip((SR + .046 - r) * .16, .003, .010)) * .7
def saw_wood(p):
    r, a, y = wheel(p); return smax(r - SR + .024, np.abs(y) - .025, .008)
def pocket(p, want):
    r, a, y = wheel(p); s = slot(a); on = (s % 12 == 0) if want == 2 else ((s % 2 == want) & (s % 12 != 0)); f = (a / (2 * np.pi) % 1) * SLOTS % 1
    side = (.5 - np.abs(f - .5)) * 2 * np.pi / SLOTS * r
    return np.where(on, np.maximum(np.maximum(.0022 - side, np.abs(r - .205) - .052), np.abs(y) - .0285), .012)
def saw_red(p): return pocket(p, 1) * .7
def saw_black(p): return pocket(p, 0) * .7
def saw_green(p): return pocket(p, 2) * .7
def saw_gold(p):
    r, a, y = wheel(p); d = np.minimum(np.hypot(r - .263, np.maximum(np.abs(y) - .024, 0)) - .0075, np.hypot(r - .146, np.maximum(np.abs(y) - .026, 0)) - .0070)
    d = np.minimum(d, smax(r - .050, np.abs(y) - .046, .012)); d = np.minimum(d, np.hypot(r, np.abs(y) - .060) - .021)
    k = np.round(a / (np.pi / 2)) * np.pi / 2; u, v = r * np.cos(a - k), r * np.sin(a - k)
    d = np.minimum(d, np.maximum(np.hypot(v, np.abs(y) - .044) - .0075, np.maximum(-u, u - .098))); return np.minimum(d, np.sqrt((u - .104) ** 2 + v * v + (np.abs(y) - .044) ** 2) - .0145)
def saw_ball(p): return np.minimum(pin(p, .205 * np.cos(1.18), .034, SZ + .205 * np.sin(1.18), .0165), pin(p, .205 * np.cos(1.18), -.034, SZ + .205 * np.sin(1.18), .0165))
def saw_haft(p):
    """The fork that holds the wheel on both sides, and the shaft."""
    x, y, z = xyz(p); d = cap(p, (0, 0, -.30), (0, 0, .42), .0185)
    s = np.abs(y); arm = np.maximum(np.abs(x) - .024, np.maximum(np.abs(s - .044) - .0075, band(z, .43, SZ + .01))); d = np.minimum(d, arm)
    return smin(d, box(p, (0, 0, .435), (.034, .056, .024), .010), .012)
def saw_grip(p): return np.minimum(wrap(p, -.12, .12, .0215, 110), wrap(p, .22, .38, .0215, 110))
def saw_cap(p): return np.minimum(pin(p, 0, 0, -.310, .032), np.maximum(np.hypot(p[..., 0], p[..., 1]) - .027, np.abs(p[..., 2] - .400) - .010))

# ---- neon greatsword ---------------------------------------------------
SIGN = [(-.082, .22), (.082, .22), (.096, .98), (.165, .98), (0, 1.27), (-.165, .98), (-.096, .98)]
def neon_shape(x, z): return poly(x, z, SIGN) - .012
def neon_panel(p):
    x, y, z = xyz(p); return smax(neon_shape(x, z), np.abs(y) - .019, .006) * .9
def neon_edge(p):
    x, y, z = xyz(p); s = neon_shape(x, z); return np.maximum(np.maximum(s - .024, -s - .002), np.abs(y) - np.clip((.026 - s) * .42, .0025, .012)) * .75
def neon_rim(p):
    x, y, z = xyz(p); s = neon_shape(x, z); return np.hypot(s + .010, np.abs(y) - .019) - .0062
def outline_points(step=.062, inset=.030):
    c = np.array([(-.064, .25), (.064, .25), (.076, 1.0), (.112, 1.004), (0, 1.205), (-.112, 1.004), (-.076, 1.0)]); out = []
    for a, b in zip(c, np.roll(c, -1, 0)):
        n = max(1, round(np.hypot(*(b - a)) / step)); out += [a + (b - a) * k / n for k in range(n)]
    return out
def neon_bulb(p):
    x, y, z = xyz(p); d = np.full(x.shape, 9., np.float32); h = np.abs(y) - .022
    for a, b in outline_points(): d = np.minimum(d, (x - a) ** 2 + (z - b) ** 2)
    return np.sqrt(d + h * h) - .0125
def neon_tube(p):
    """The bent glass: a lightning stroke that ends in an arrow."""
    x, y, z = xyz(p); h = np.abs(y) - .030; d = np.full(x.shape, 9., np.float32); w = [(-.0, .32), (.028, .42), (-.028, .50), (.028, .62), (-.028, .70), (.028, .82), (-.028, .90), (0, 1.0), (0, 1.12)]
    for (ax, az), (bx, bz) in list(zip(w, w[1:])) + [((-.045, 1.055), (0, 1.125)), ((.045, 1.055), (0, 1.125))]:
        ex, ez = bx - ax, bz - az; t = np.clip(((x - ax) * ex + (z - az) * ez) / (ex * ex + ez * ez), 0, 1); d = np.minimum(d, np.hypot(x - ax - ex * t, z - az - ez * t))
    return np.hypot(d, h) - .0085
def star(x, z, r0, r1, n=8):
    a = np.arctan2(z, x); r = np.hypot(x, z); f = np.abs((a / (2 * np.pi) * n) % 1 - .5) * 2; return (r - (r0 + (r1 - r0) * f ** 1.5)) * .55
def neon_star(p):
    x, y, z = xyz(p); return smax(star(x, z - .185, .050, .150), np.abs(y) - .030 + .10 * np.hypot(x, z - .185), .005) * .8
def neon_heart(p): x, y, z = xyz(p); return ell(p, (0, 0, .185), (.032, .037, .032))
def neon_grip(p): return np.minimum(wrap(p, -.20, .10, .0205, 120), cap(p, (0, 0, -.22), (0, 0, .16), .0165))
def neon_pommel(p):
    x, y, z = xyz(p); return np.minimum(smax(star(x, z + .245, .030, .052, 6) - .006, np.abs(y) - .016, .006), np.maximum(np.hypot(x, y) - .027, np.abs(z + .205) - .010))

# ---- scythe ------------------------------------------------------------
YZ = 1.02
def scythe_edge_line(x):
    """The blade's back and its edge, along x to the left."""
    t = np.clip(-x / .80, 0, 1); back = YZ + .055 + .10 * np.sin(np.pi * t * .62) - .30 * t ** 2.3; return t, back, back - .205 * (1 - t) ** .62 - .012 * np.sin(t * 40) * (1 - t)
def scythe_shape(p, grow=0.):
    x, y, z = xyz(p); t, back, edge = scythe_edge_line(x); return np.maximum(np.maximum(z - back, edge - z) * .72, np.maximum(x - .015, -x - .80)) - grow
def scythe_ice(p):
    x, y, z = xyz(p); s = scythe_shape(p); t, back, edge = scythe_edge_line(x); u = np.clip((z - edge) / np.maximum(back - edge, .004), 0, 1)
    f = .0018 * np.sign(np.sin(x * 38 + z * 21)); return np.maximum(s, np.abs(y) - np.clip(.003 + .016 * u, .003, .016) - f * (u > .15)) * .7
def scythe_back(p):
    """The old sledge runner along the back."""
    x, y, z = xyz(p); t, back, edge = scythe_edge_line(x); return np.maximum(np.maximum(np.abs(z - back + .004) * .72 - .0125, np.abs(y) - .0165 + .008 * t), np.maximum(x - .04, -x - .79)) * .9
def scythe_wood(p):
    x, y, z = xyz(p); c = .030 * np.sin((z - .1) * 3.1); dc = .093 * np.cos((z - .1) * 3.1); d = np.maximum(tube(p, .0175 + .0012 * np.sin(z * 34), c, dc), band(z, -.56, YZ + .07)); g = .030 * np.sin(1.24)
    return smin(d, np.minimum(cap(p, (.030, 0, .50), (.120, 0, .52), .0135), cap(p, (.120, 0, .47), (.120, 0, .575), .0165)), .012)
def scythe_wool(p, red):
    x, y, z = xyz(p); c = .030 * np.sin((z - .1) * 3.1); r = np.hypot(x - c, y); a = np.arctan2(y, x - c); k = np.abs(((a * 4 / np.pi) % 2) - 1); w = ((z + .14) / .070) % 1
    mark = (np.abs(w - .5) < .10 + .22 * k); mark = mark if red else ~mark
    return np.where(mark, np.maximum(r - .0265 - .0022 * np.abs(np.sin(z * 260)), band(z, -.14, .21)), .008) * .7
def scythe_red(p): return scythe_wool(p, True)
def scythe_white(p): return scythe_wool(p, False)
def scythe_iron(p):
    x, y, z = xyz(p); c = .030 * np.sin((z - .1) * 3.1); d = np.maximum(np.hypot(x - c, y) - .0275, np.abs(z - YZ - .015) - .062); d = np.minimum(d, np.maximum(np.hypot(x - c, y) - .0245, np.abs(z + .545) - .028))
    return np.minimum(d, cap(p, (-.030 * np.sin(2.05) * 1. , 0, -.57), (-.026, 0, -.66), .013, .003))
def scythe_gem(p):
    x, y, z = xyz(p); return (np.abs(x - .008) * .9 + np.abs(y) * 1.05 + np.abs(z - YZ - .125) * .52 - .046) * .62
def scythe_bloom(p):
    """A flower frozen where the blade begins."""
    x, y, z = xyz(p); d = 9.; h = np.abs(y) - .017
    for a, b, k in ((-.115, YZ + .055, .036), (-.215, YZ + .070, .028), (-.300, YZ + .062, .021)):
        u, w = x - a, z - b; r = np.hypot(u, w); d = np.minimum(d, np.maximum(r - k * (.60 + .45 * np.abs(np.cos(np.arctan2(w, u) * 2.5))), np.abs(h) - .0035))
    return d * .6
def scythe_yolk(p):
    d = 9.; q = np.stack([p[..., 0], np.abs(p[..., 1]) - .019, p[..., 2]], -1)
    for a, b, k in ((-.115, YZ + .055, .012), (-.215, YZ + .070, .0095), (-.300, YZ + .062, .0075)): d = np.minimum(d, pin(q, a, 0, b, k))
    return d

# ---- stove gauntlets ---------------------------------------------------
HX, HY, HZ = .030, .004, .010                                                                 # the middle of the fist
def stove(p): return p[..., 0] - HX, p[..., 1] - HY, p[..., 2] - HZ
def rbox(x, y, z, hx, hy, hz, r):
    q = np.stack([np.abs(x) - hx + r, np.abs(y) - hy + r, np.abs(z) - hz + r], -1); return np.minimum(q.max(-1), 0) + L(np.maximum(q, 0)) - r
def stove_body(p):
    x, y, z = stove(p); d = rbox(x, y, z, .108, .096 + .012 * np.cos(np.clip(x, -.1, .1) * 14), .100, .040); d = np.maximum(d, -rbox(x + .06, y, z, .115, .062, .066, .03))
    return np.maximum(d, -np.maximum(np.maximum(np.hypot(y, z) - .056, .090 - x), -9.))
def stove_iron(p):
    x, y, z = stove(p); r = np.hypot(y, z); d = np.maximum(np.abs(r - .062) - .0095, np.abs(x - .108) - .010)                             # the ring of the door
    for k in (-.032, 0, .032): d = np.minimum(d, np.maximum(cap(np.stack([x, y, z], -1), (.108, k, -.06), (.108, k, .06), .0068), r - .062))
    d = np.minimum(d, np.maximum(np.abs(rbox(x, y, z, .200, .094, .098, .040)) - .0075, np.abs(x + .092) - .013))                           # the rim at the wrist
    d = np.minimum(d, np.maximum(np.hypot(x + .030, z) - .030, band(y, .085, .165))); d = np.minimum(d, np.maximum(np.hypot(x + .030, z) - .037, np.abs(y - .118) - .007))
    hat = np.maximum(np.hypot(x + .030, z) - np.clip((.222 - y) * 1.6, 0, .050), band(y, .186, .222)); return np.minimum(np.minimum(d, hat * .6), cap(np.stack([x, y, z], -1), (-.030, .16, 0), (-.030, .20, 0), .0095))
def stove_brass(p):
    x, y, z = stove(p); q = np.stack([x, y, z], -1); d = np.minimum(cap(q, (.112, -.022, .083), (.112, .022, .083), .0080), L(q - V(.112, 0, -.082)) - .0125)
    for a in (-.060, .060):                                                                    # knuckles: four studs on the edge above the door
        for b in (-.026, .026): d = np.minimum(d, L(q - V(.088, .088, a * .9 if b < 0 else a * .32)) - .0175)
    return d
def stove_fire(p):
    x, y, z = stove(p); return ell(np.stack([x, y, z], -1), (.076, 0, 0), (.024, .053, .053))
def stove_dots(p):
    x, y, z = stove(p); b = rbox(x, y, z, .108, .096 + .012 * np.cos(np.clip(x, -.1, .1) * 14), .100, .040); d = 9.
    for a in (-.045, .015): d = np.minimum(d, np.minimum(np.hypot(x - a, np.abs(y) - .036), np.hypot(x - a - .030, y)) - .0105)
    return np.maximum(np.maximum(d, .07 - np.abs(z)), b - .0022) * .8
def stove_cuff(p):
    x, y, z = stove(p); t = np.clip((-.09 - x) / .13, 0, 1); r = np.hypot(y * 1.05, z); return np.maximum(np.abs(r - .062 - .020 * t - .002 * np.cos(x * 180)) - .0075, band(x, -.225, -.088)) * .85

# -------------------------------------------------------------------------
box_ = lambda x0, x1, y, z0, z1: (x0, x1, y, z0, z1)
PARTS = {      # weapon: part: shape, its box (x from and to, half the thickness or from and to, z from and to), size of the grid
    "bow": {"bow_stave": (bow_stave, -.38, .06, .035, -.86, .86, .005), "bow_rings": (bow_rings, -.36, .06, .035, -.81, .81, .0042), "bow_cloth": (bow_cloth, -.02, .06, .035, -.09, .09, .0035), "bow_string": (bow_string, -.35, -.305, .01, -.82, .82, .0028), "bow_gourd": (bow_gourd, -.09, .20, .16, -.61, -.27, .005),
        "bow_mark": (bow_mark, -.03, .15, .16, -.61, -.27, .0042), "bow_vine": (bow_vine, -.30, .02, .035, .26, .72, .0035), "bow_leaf": (bow_leaf, -.36, .12, .075, -.62, .74, .0035), "bow_petal": (bow_petal, -.33, .08, .055, -.39, .80, .0032), "bow_heart": (bow_heart, -.33, .08, .055, -.39, .80, .0032),
        "arrow_wood": (arrow_wood, -.015, .015, .015, -.04, .74, .003), "arrow_bud": (arrow_bud, -.04, .04, .04, .69, .84, .0025), "arrow_feather": (arrow_feather, -.045, .045, .045, .005, .16, .0025)},
    "knife": {"knife_steel": (knife_steel, -.055, .10, .015, .08, .75, .0032), "knife_tile": (knife_tile, -.05, .08, .015, .12, .62, .003), "knife_mark": (knife_mark, -.05, .08, .015, .12, .62, .0021), "knife_brass": (knife_brass, -.08, .08, .03, -.19, .13, .0032), "knife_grip": (knife_grip, -.035, .035, .03, -.155, .10, .0032),
        "knife_ribbon_a": (knife_ribbon_a, -.15, .04, .05, -.45, -.15, .0026), "knife_ribbon_b": (knife_ribbon_b, -.05, .06, .05, -.50, -.15, .0026), "knife_ribbon_c": (knife_ribbon_c, -.04, .15, .05, -.43, -.15, .0026)},
    "chain": {"chain_grip": (chain_grip, -.035, .035, .035, -.17, .19, .0035), "chain_iron": (chain_iron, -.11, .11, .04, -.18, .24, .0035), "chain_link": (chain_link, -.045, .045, .018, -.075, .075, .0028), "chain_buoy": (chain_buoy, -.12, .12, .12, .02, .31, .0055), "chain_stripe": (chain_stripe, -.12, .12, .12, .12, .21, .005), "chain_hook": (chain_hook, -.18, .18, .18, -.04, .43, .0048), "chain_gold": (chain_gold, -.125, .125, .125, .10, .43, .004)},
    "kilij": {"kilij_steel": (kilij_steel, -.06, .24, .015, .04, .89, .0032), "kilij_gold": (kilij_gold, -.14, .14, .03, -.16, .14, .003), "kilij_grip": (kilij_grip, -.03, .065, .03, -.15, .075, .003),
        "tray_dish": (tray_dish, TX - .34, TX + .34, (.045, .10), -.34, .34, .0045), "tray_rim": (tray_rim, TX - .35, TX + .35, (.040, .10), -.35, .35, .0042), "tray_blue": (tray_blue, TX - .32, TX + .32, (.060, .10), -.32, .32, .0030), "tray_red": (tray_red, TX - .22, TX + .22, (.070, .10), -.22, .22, .0026), "tray_boss": (tray_boss, TX - .09, TX + .09, (.058, .165), -.09, .09, .0032), "tray_strap": (tray_strap, -.19, .03, (-.06, .085), -.10, .10, .0038)},
    "saw": {"saw_teeth": (saw_teeth, -.36, .36, .016, SZ - .36, SZ + .36, .0038), "saw_wood": (saw_wood, -.30, .30, .032, SZ - .30, SZ + .30, .0055), "saw_red": (saw_red, -.27, .27, .034, SZ - .27, SZ + .27, .0034), "saw_black": (saw_black, -.27, .27, .034, SZ - .27, SZ + .27, .0034), "saw_green": (saw_green, -.27, .27, .034, SZ - .27, SZ + .27, .0034),
        "saw_gold": (saw_gold, -.285, .285, .09, SZ - .285, SZ + .285, .0038), "saw_ball": (saw_ball, .04, .12, .06, SZ + .15, SZ + .23, .003), "saw_haft": (saw_haft, -.05, .05, .07, -.33, SZ + .03, .0042), "saw_grip": (saw_grip, -.035, .035, .035, -.14, .40, .0035), "saw_cap": (saw_cap, -.045, .045, .045, -.36, .42, .0035)},
    "neon": {"neon_panel": (neon_panel, -.19, .19, .025, .19, 1.30, .005), "neon_edge": (neon_edge, -.23, .23, .018, .17, 1.34, .0045), "neon_rim": (neon_rim, -.19, .19, .032, .19, 1.30, .0040), "neon_bulb": (neon_bulb, -.14, .14, .040, .22, 1.23, .0035), "neon_tube": (neon_tube, -.07, .07, .045, .29, 1.15, .0032),
        "neon_star": (neon_star, -.17, .17, .036, .015, .355, .0038), "neon_heart": (neon_heart, -.04, .04, .045, .145, .225, .003), "neon_grip": (neon_grip, -.035, .035, .035, -.24, .18, .0035), "neon_pommel": (neon_pommel, -.075, .075, .035, -.32, -.18, .0032)},
    "scythe": {"scythe_ice": (scythe_ice, -.82, .035, .024, .66, 1.21, .0042), "scythe_back": (scythe_back, -.81, .06, .022, .72, 1.21, .0040), "scythe_wood": (scythe_wood, -.06, .15, .035, -.60, 1.11, .0042), "scythe_red": (scythe_red, -.06, .06, .035, -.16, .23, .0029), "scythe_white": (scythe_white, -.06, .06, .035, -.16, .23, .0029),
        "scythe_iron": (scythe_iron, -.07, .06, .035, -.68, 1.12, .0036), "scythe_gem": (scythe_gem, -.07, .08, .055, 1.04, 1.25, .0035), "scythe_bloom": (scythe_bloom, -.34, -.06, .024, 1.02, 1.15, .0026), "scythe_yolk": (scythe_yolk, -.32, -.09, .034, 1.04, 1.12, .0026)},
    "stove": {"stove_body": (stove_body, -.10, .16, .13, -.11, .13, .0042), "stove_iron": (stove_iron, -.09, .17, (-.12, .24), -.12, .14, .0038), "stove_brass": (stove_brass, .08, .17, (-.05, .13), -.10, .12, .0032), "stove_fire": (stove_fire, .07, .14, .065, -.05, .075, .004), "stove_dots": (stove_dots, -.05, .10, .06, -.11, .13, .0028), "stove_cuff": (stove_cuff, -.21, -.04, .10, -.09, .11, .0042)}}
# What the left hand wears: all of it, or (the pair) a second copy in the mirror.
LEFT = {"bow_stave", "bow_rings", "bow_cloth", "bow_string", "bow_gourd", "bow_mark", "bow_vine", "bow_leaf", "bow_petal", "bow_heart", "tray_dish", "tray_rim", "tray_blue", "tray_red", "tray_boss", "tray_strap"}
PAIR = {*PARTS["knife"], *PARTS["stove"]}
HANDS = WEAR + [("J_Bip_L_Hand", 0, (-.616, 1.533, -.029))]
def hands(part, v):
    W = np.zeros((len(v), 4), np.float32); W[:, 0] = 1; return np.tile(np.uint8([2 if part in LEFT or part.endswith("_left") else 1, 0, 0, 0]), (len(v), 1)), W

def make(a):
    name, (f, x0, x1, y, z0, z1, h) = a; y = y if isinstance(y, tuple) else (-y, y)
    g = lambda p: f(np.stack(flat(p), -1)); m = thin(g, mesh(g, (BX + x0, Y + y[0], -z1), (BX + x1, Y + y[1], -z0), h), .4); out = {}
    if not name in LEFT: out[name] = m
    if name in LEFT or name in PAIR: out[name + ("_left" if name in PAIR else "")] = (m[0] * V(-1, 1, 1), m[1] * V(-1, 1, 1), m[2][:, ::-1])
    return out

if __name__ == "__main__":
    want = sys.argv[1:] or list(PARTS); jobs = [(n, a) for w in want for n, a in PARTS[w].items()]
    with Pool(4) as pool: done = pool.map(make, jobs, 1)
    for w in want: write_glb(OUT / f"arms_{w}.glb", "Weapons", {n: m for (k, _), d in zip(jobs, done) if k in PARTS[w] for n, m in d.items()}, HANDS, hands)

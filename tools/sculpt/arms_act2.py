"""Sculpts the weapons of Act 2. They bind to the hands like those in arms.py; those worn on the left are mirrored.

A berimbau that is a bow, a pair of machetes with tiled blades, a scythe of ice, a sword and shield, a spiked ball on a chain, and five elemental swords: fire, ice, lightning, leaf and rock.
Run it to write all, or name the weapons to look at: python tools/sculpt/arms_act2.py bow fire (writes only those).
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

# ---- sword and shield --------------------------------------------------
def smooth(t, a, b): u = np.clip((t - a) / (b - a), 0, 1); return u * u * (3 - 2 * u)
def grip_(p, a, b, r, k=120): return np.minimum(wrap(p, a, b, r, k), np.maximum(np.hypot(p[..., 0], p[..., 1]) - r + .003, band(p[..., 2], a - .01, b + .01)))
def horns(p, pts, r0, r1):
    """A guard: the same bent, tapering bar to both sides."""
    q = sx(p); d = 9.; n = len(pts) - 1
    for k, (a, b) in enumerate(zip(pts, pts[1:])): d = np.minimum(d, cap(q, (a[0], 0, a[1]), (b[0], 0, b[1]), r0 + (r1 - r0) * k / n, r0 + (r1 - r0) * (k + 1) / n))
    return d
def sword_steel(p):
    x, y, z = xyz(p); w = np.minimum(.036 - .008 * np.clip(z / .85, 0, 1), (.985 - z) * .36); s = np.maximum((np.abs(x) - w) * .94, .05 - z)
    return np.maximum(plate(s, y, .0095, .5), -np.maximum(np.maximum(np.abs(x) - .0085, band(z, .13, .66)), .0062 - np.abs(y)))
def sword_gold(p):
    x, y, z = xyz(p); d = smin(horns(p, [(0, .078), (.070, .080), (.118, .100)], .0135, .0105), box(p, (0, 0, .080), (.026, .019, .020), .008), .01); d = np.minimum(d, L(sx(p) - V(.122, 0, .102)) - .0165)
    return np.minimum(d, smax(np.hypot(x, z + .150) - .033, np.abs(y) - .015, .006))
def sword_gem(p): x, y, z = xyz(p); return np.minimum(ell(p, (0, 0, -.150), (.019, .021, .019)), ell(p, (0, 0, .080), (.012, .024, .012)))
def sword_grip(p): return grip_(p, -.115, .060, .0178)
TX, TY = -.055, .066                                                                          # the shield sits on the back of the hand
def shield(p):
    x, y, z = xyz(p); u, v = x - TX, z; w = .262 * np.where(v > 0, 1., 1 - np.clip(-v / .40, 0, 1.2) ** 2.1); top = .275 + .030 * np.cos(np.clip(u / .262, -1, 1) * np.pi * 2) * (np.abs(u) < .262)
    return np.maximum((np.abs(u) - w) * .80, v - top), u, v, y - TY - .055 * (1 - (u / .262) ** 2)
def shield_field(p): s, u, v, h = shield(p); return np.maximum(s, np.abs(h) - .010) * .8
def shield_pale(p):
    """The pale half: the shield is parted down the middle."""
    s, u, v, h = shield(p); return np.maximum(np.maximum(s + .02, u), np.abs(h - .003) - .0095) * .8
def shield_rim(p):
    s, u, v, h = shield(p); d = np.maximum(np.abs(s + .012) - .017, np.abs(h - .001) - .0165)
    for a, b in ((-.235, .20), (.235, .20), (-.235, .02), (.235, .02), (-.165, -.215), (.165, -.215), (0, .285), (0, -.370)): d = np.minimum(d, np.sqrt((u - a) ** 2 + (v - b) ** 2 + (h - .014) ** 2) - .0125)
    return d * .8
def shield_mark(p):
    """A sprout: the Seed, with two leaves."""
    s, u, v, h = shield(p); d = np.maximum(np.abs(u) - .0085, band(v, -.17, .06)); d = np.minimum(d, np.hypot(u, (v + .175) * .8) - .036)
    q = np.abs(u); t = np.clip(((q - .008) * .74 + (v - .01) * .67) / .185, 0, 1); side = -(q - .008) * .67 + (v - .01) * .74
    leaf_ = np.maximum(np.abs(side - .020 * np.sin(np.pi * t)) - .046 * np.clip(np.sin(np.pi * t ** .85), 0, 1) ** .9, np.maximum(-((q - .008) * .74 + (v - .01) * .67), (q - .008) * .74 + (v - .01) * .67 - .185)); leaf_ = np.maximum(leaf_, .0035 - np.abs(side - .020 * np.sin(np.pi * t)))
    return np.maximum(np.minimum(d, leaf_), np.abs(h - .010) - .0075) * .7
def shield_strap(p):
    x, y, z = xyz(p); return np.minimum(box(p, (-.01, .040, 0), (.020, .010, .100), .008), np.minimum(box(p, (-.01, .070, .095), (.018, .035, .010), .006), box(p, (-.01, .070, -.095), (.018, .035, .010), .006)))

# ---- spiked ball on a chain --------------------------------------------
def star_grip(p): return grip_(p, -.17, .14, .0205, 100)
def star_iron(p):
    x, y, z = xyz(p); r = np.hypot(x, y); d = np.maximum(r - .029, np.abs(z - .150) - .018); d = np.minimum(d, np.maximum(r - .029, np.abs(z + .180) - .014)); d = np.minimum(d, np.maximum(r - .0255, np.abs(z + .015) - .008))
    d = np.minimum(d, cap(p, (0, 0, -.19), (0, 0, -.245), .022, .003)); return np.minimum(d, np.hypot(np.hypot(x, z - .188) - .024, y) - .0080)
def star_link(p):
    """One link, 0.12 long, around zero."""
    x, y, z = xyz(p); q = np.maximum(np.abs(z) - .030, 0); return np.hypot(np.hypot(x, q) - .0245, y) - .0088
SPIKES = 26; BALL = V(0, 0, .185)
_k = np.arange(SPIKES) + .5; _a = np.arccos(1 - 2 * _k / SPIKES); _b = np.pi * (1 + 5 ** .5) * _k
THORNS = np.stack([np.sin(_a) * np.cos(_b), np.sin(_a) * np.sin(_b), np.cos(_a)], -1).astype(np.float32); THORNS = THORNS[THORNS[:, 2] > -.93]      # none where the chain begins
def thorn(p):
    q = p - BALL; t = (q @ THORNS.T).max(-1); return t, np.sqrt(np.maximum((q * q).sum(-1) - t * t, 0)), L(q)
def star_ball(p):
    t, side, r = thorn(p); x, y, z = xyz(p); d = np.minimum(r - .135, np.maximum(side - .042, r - .143)); d = np.minimum(d, np.hypot(np.hypot(x, z - .012) - .023, y) - .0085)
    return np.minimum(d, np.maximum(np.hypot(x, y) - .040, np.abs(z - .050) - .012))
def star_spike(p):
    t, side, r = thorn(p); return np.maximum(side - .032 * np.clip((.245 - t) / .11, 0, 1.2), .12 - t) * .9

# ---- elemental swords --------------------------------------------------
def lick(z, k, w, more):
    """Tongues of flame along an edge: each swells, points up and out, and ends at once."""
    u = (z * k) % 1; return w + more * u * u
def fire_shape(x, z):
    t = np.clip((z - .08) / .97, 0, 1); c = .022 * np.sin(z * 7.5) * t; fade = 1 - t ** 3.2; x = x - c
    up = z - 1.5 * np.abs(x)                                                                  # so that the tips point up
    return np.where(x > 0, x - lick(up, 5.6, .036, .058) * fade, -x - lick(up + .09, 5.6, .036, .058) * fade)
def fire_blade(p): x, y, z = xyz(p); return plate(np.maximum(fire_shape(x, z), band(z, .07, 1.05)) * .55, y, .0125, .4)
def fire_core(p):
    x, y, z = xyz(p); t = np.clip((z - .08) / .97, 0, 1); q = x - .022 * np.sin(z * 7.5) * t; w = (.0125 + .009 * np.sin(z * 39) * np.sign(q)) * (1 - t ** 2.5)
    return np.maximum(np.maximum(np.abs(q) - w, band(z, .12, .95)), np.abs(y) - .0145) * .7
def fire_guard(p):
    d = np.minimum(horns(p, [(0, .080), (.060, .070), (.110, .095), (.128, .150), (.112, .200)], .018, .002), horns(p, [(.045, .078), (.075, .115), (.072, .160)], .013, .002)); d = np.minimum(d, horns(p, [(.09, .080), (.150, .070), (.185, .098)], .012, .002))
    return np.minimum(d, np.maximum(np.hypot(p[..., 0], p[..., 1]) - .025, np.abs(p[..., 2] + .135) - .012))
def fire_gem(p): return np.minimum(ell(p, (0, 0, .083), (.018, .025, .024)), smax(ell(p, (0, 0, -.170), (.024, .024, .036)), -.2 - p[..., 2], .01))
def fire_grip(p): return grip_(p, -.125, .062, .0182)

ICE = [(-.040, .10), (-.074, .30), (-.050, .355), (-.086, .60), (-.058, .67), (-.066, .80), (.004, 1.09), (.040, .86), (.066, .82), (.052, .54), (.080, .46), (.046, .39), (.056, .22), (.040, .10)]
def ice_blade(p): x, y, z = xyz(p); return np.maximum(poly(x, z, ICE), np.abs(y) - np.clip(-poly(x, z, ICE) * .50 + .002, .002, .030) - .0035 * np.sign(np.sin(x * 55 + z * 23)) * (np.abs(x) < .04)) * .75
def ice_vein(p):
    x, y, z = xyz(p); d = 9.
    for (a, b), (c, e) in (((0, .14), (-.012, .42)), ((-.012, .42), (.012, .62)), ((.012, .62), (.002, .96)), ((-.012, .42), (-.050, .54)), ((.012, .62), (.040, .74)), ((-.006, .28), (.034, .40)), ((.007, .74), (-.030, .86))):
        ex, ez = c - a, e - b; t = np.clip(((x - a) * ex + (z - b) * ez) / (ex * ex + ez * ez), 0, 1); d = np.minimum(d, np.hypot(x - a - ex * t, z - b - ez * t) - .0045 * (1 - .6 * t))
    return np.maximum(np.maximum(d, np.abs(y) - .0345), poly(x, z, ICE) + .006) * .7
def shard(p, a, b, r):
    """A six-sided crystal from a to b."""
    a, b = np.float32(a), np.float32(b); ax = (b - a) / np.linalg.norm(b - a); n = np.cross(ax, (0, 1, 0)).astype(np.float32); n /= np.linalg.norm(n); m = np.cross(n, ax).astype(np.float32); q = p - a; t = q @ ax; u, v = np.abs(q @ n), np.abs(q @ m); l = np.linalg.norm(b - a)
    return np.maximum(np.maximum(u, u * .5 + v * .866) - r * np.clip((l - t) / (l * .45), 0, 1), -t) * .85
def ice_guard(p):
    d = 9.
    for m in (-1, 1):
        for b, r in (((.160, 0, .070), .022), ((.125, .012, .150), .020), ((.075, -.012, .185), .016), ((.105, -.010, .020), .015)): d = np.minimum(d, shard(p, (0, 0, .080), (b[0] * m, b[1], b[2]), r))
    return np.minimum(d, shard(p, (0, 0, -.115), (0, 0, -.225), .027))
def ice_band(p):
    r = np.hypot(p[..., 0], p[..., 1]); return np.minimum(np.maximum(r - .0255, np.abs(p[..., 2] + .118) - .010), np.maximum(r - .0255, np.abs(p[..., 2] - .055) - .009))
def ice_grip(p): return grip_(p, -.115, .055, .0182)

BOLT = [(-.036, .10), (.046, .10), (.024, .37), (.092, .395), (.044, .69), (.092, .715), (-.012, 1.12), (.006, .815), (-.058, .79), (-.016, .505), (-.082, .475)]
def volt_blade(p): x, y, z = xyz(p); return plate(poly(x, z, BOLT) - .003, y, .0125, .5)
def volt_core(p):
    x, y, z = xyz(p); return np.maximum(poly(x, z, BOLT) + .0155, np.abs(y) - .0145) * .8
def volt_guard(p):
    d = np.minimum(horns(p, [(0, .080), (.080, .062), (.066, .120), (.135, .108), (.120, .205)], .015, .004), box(p, (0, 0, .080), (.030, .020, .018), .007))
    return np.minimum(d, np.maximum(np.hypot(p[..., 0], p[..., 1]) - .025, np.abs(p[..., 2] + .125) - .011))
def volt_orb(p): return np.minimum(pin(p, 0, 0, -.160, .028), np.minimum(ell(p, (0, 0, .080), (.014, .026, .014)), L(sx(p) - V(.119, 0, .212)) - .011))
def volt_grip(p): return grip_(p, -.115, .060, .0182, 95)

def leaf_shape(x, z):
    t = np.clip((z - .09) / .98, 0, 1); w = .100 * np.clip(np.sin(np.pi * t ** .72), 0, 1) ** .85 + .010 * (1 - t); return (np.abs(x) - w - .007 * ((z * 17) % 1) * np.sin(np.pi * t)) * .8
def leaf_blade(p): x, y, z = xyz(p); return plate(np.maximum(leaf_shape(x, z), band(z, .08, 1.07)), y, .0115, .25)
def leaf_vein(p):
    x, y, z = xyz(p); t = np.clip((z - .09) / .98, 0, 1); side = np.abs((((z - 1.15 * np.abs(x)) / .088) % 1) - .5) * .088 * .66 - .0026; d = np.minimum(np.maximum(side, leaf_shape(x, z) + .014), np.maximum(np.abs(x) - .0085 * (1 - t) - .001, band(z, .09, 1.03)))
    return np.maximum(d, np.abs(y) - .0135) * .7
def leaf_guard(p):
    """Two leaves that spread from the hilt."""
    q = sx(p); d = 9.
    for a, b, wide in (((.012, .074), (.170, .110), .034), ((.012, .070), (.120, .018), .024)):
        ex, ez = b[0] - a[0], b[1] - a[1]; l = np.hypot(ex, ez); u = ((q[..., 0] - a[0]) * ex + (q[..., 2] - a[1]) * ez) / l; v = (-(q[..., 0] - a[0]) * ez + (q[..., 2] - a[1]) * ex) / l; t = np.clip(u / l, 0, 1)
        d = np.minimum(d, np.maximum(np.maximum(np.abs(v) - wide * np.clip(np.sin(np.pi * t ** .8), 0, 1) ** .9, np.abs(q[..., 1]) - .0075 + .004 * t), np.maximum(-u, u - l)) * .8)
    return d
def leaf_petal(p):
    x, y, z = xyz(p); w = z - .082; r = np.hypot(x, w); a = np.arctan2(w, x); return np.maximum(r - .052 * (.60 + .45 * np.abs(np.cos(a * 2.5 + .785))), np.abs(np.abs(y) - .017 - 3 * r * r) - .0055) * .6
def leaf_heart(p): x, y, z = xyz(p); return np.sqrt(x * x + (z - .082) ** 2 + (np.abs(y) - .022) ** 2) - .0145
def leaf_wood(p): x, y, z = xyz(p); return np.minimum(np.maximum(np.hypot(x, y) - .0185 - .0016 * np.sin(z * 60 + np.arctan2(y, x) * 2), band(z, -.14, .085)), ell(p, (0, 0, -.150), (.027, .027, .030)))
def leaf_vine(p):
    x, y, z = xyz(p); w = np.arctan2(y, x) - z * 62; return np.maximum(np.hypot(np.hypot(x, y) - .0205, (np.mod(w + np.pi, 2 * np.pi) - np.pi) * .0125) - .0050, band(z, -.125, .06)) * .7

ROCK = [(-.082, .13), (.080, .13), (.100, .33), (.086, .39), (.104, .60), (.110, .80), (.084, .90), (.062, 1.03), (-.028, 1.09), (-.098, .97), (-.092, .74), (-.108, .66), (-.104, .44), (-.088, .38)]
def rock_blade(p):
    x, y, z = xyz(p); s = poly(x, z, ROCK) - .004; chip = .0045 * np.sign(np.sin(x * 41 + z * 17)) + .0035 * np.sign(np.sin(z * 29 - x * 33 + 1.)); return np.maximum(s + np.abs(chip) * (s > -.02), np.abs(y) - np.clip(.010 - s * .62, .008, .034) - chip * .8) * .7
def rock_rune(p):
    x, y, z = xyz(p); d = 9.
    for k, c in enumerate((.29, .45, .61, .77, .91)):
        w = z - c; m = np.abs(np.abs(x) + np.abs(w) - .040) * .7 if k % 2 == 0 else np.minimum(np.abs(w - np.abs(x) * .8 + .022), np.abs(w - np.abs(x) * .8 - .010)) * .78 + 9. * (np.abs(x) > .036)
        d = np.minimum(d, np.minimum(m, np.hypot(x, w) - .004 if k % 2 == 0 else 9.))
    return np.maximum(d - .0052, np.abs(y) - .0425) * .7
def rock_gold(p):
    x, y, z = xyz(p); d = smax(np.abs(x) - .098, np.maximum(np.abs(z - .170) - .022, np.abs(y) - .043), .008); d = np.minimum(d, box(p, (0, 0, .095), (.125, .030, .026), .010)); return np.minimum(d, box(p, (0, 0, -.185), (.034, .030, .026), .010))
def rock_gem(p): return np.minimum(ell(p, (0, 0, .095), (.018, .036, .015)), ell(p, (0, 0, -.185), (.015, .035, .013)))
def rock_grip(p): return grip_(p, -.165, .070, .0205, 105)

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

# -------------------------------------------------------------------------
PARTS = {      # weapon: part: shape, its box (x from and to, half the thickness or from and to, z from and to), size of the grid
    "bow": {"bow_stave": (bow_stave, -.38, .06, .035, -.86, .86, .005), "bow_rings": (bow_rings, -.36, .06, .035, -.81, .81, .0042), "bow_cloth": (bow_cloth, -.02, .06, .035, -.09, .09, .0035), "bow_string": (bow_string, -.35, -.305, .01, -.82, .82, .0028), "bow_gourd": (bow_gourd, -.09, .20, .16, -.61, -.27, .005),
        "bow_mark": (bow_mark, -.03, .15, .16, -.61, -.27, .0042), "bow_vine": (bow_vine, -.30, .02, .035, .26, .72, .0035), "bow_leaf": (bow_leaf, -.36, .12, .075, -.62, .74, .0035), "bow_petal": (bow_petal, -.33, .08, .055, -.39, .80, .0032), "bow_heart": (bow_heart, -.33, .08, .055, -.39, .80, .0032),
        "arrow_wood": (arrow_wood, -.015, .015, .015, -.04, .74, .003), "arrow_bud": (arrow_bud, -.04, .04, .04, .69, .84, .0025), "arrow_feather": (arrow_feather, -.045, .045, .045, .005, .16, .0025)},
    "knife": {"knife_steel": (knife_steel, -.055, .10, .015, .08, .75, .0032), "knife_tile": (knife_tile, -.05, .08, .015, .12, .62, .003), "knife_mark": (knife_mark, -.05, .08, .015, .12, .62, .0021), "knife_brass": (knife_brass, -.08, .08, .03, -.19, .13, .0032), "knife_grip": (knife_grip, -.035, .035, .03, -.155, .10, .0032),
        "knife_ribbon_a": (knife_ribbon_a, -.15, .04, .05, -.45, -.15, .0026), "knife_ribbon_b": (knife_ribbon_b, -.05, .06, .05, -.50, -.15, .0026), "knife_ribbon_c": (knife_ribbon_c, -.04, .15, .05, -.43, -.15, .0026)},
    "scythe": {"scythe_ice": (scythe_ice, -.82, .035, .024, .66, 1.21, .0042), "scythe_back": (scythe_back, -.81, .06, .022, .72, 1.21, .0040), "scythe_wood": (scythe_wood, -.06, .15, .035, -.60, 1.11, .0042), "scythe_red": (scythe_red, -.06, .06, .035, -.16, .23, .0029), "scythe_white": (scythe_white, -.06, .06, .035, -.16, .23, .0029),
        "scythe_iron": (scythe_iron, -.07, .06, .035, -.68, 1.12, .0036), "scythe_gem": (scythe_gem, -.07, .08, .055, 1.04, 1.25, .0035), "scythe_bloom": (scythe_bloom, -.34, -.06, .024, 1.02, 1.15, .0026), "scythe_yolk": (scythe_yolk, -.32, -.09, .034, 1.04, 1.12, .0026)},
    "sword": {"sword_steel": (sword_steel, -.045, .045, .016, .03, 1.0, .0032), "sword_gold": (sword_gold, -.15, .15, .03, -.20, .13, .0032), "sword_gem": (sword_gem, -.03, .03, .03, -.18, .10, .0028), "sword_grip": (sword_grip, -.03, .03, .03, -.14, .08, .003),
        "shield_field": (shield_field, TX - .30, TX + .30, (.02, .15), -.43, .33, .0055), "shield_pale": (shield_pale, TX - .30, TX + .02, (.02, .15), -.43, .33, .005), "shield_rim": (shield_rim, TX - .31, TX + .31, (.02, .16), -.44, .34, .0048), "shield_mark": (shield_mark, TX - .20, TX + .20, (.08, .16), -.25, .24, .0032), "shield_strap": (shield_strap, -.05, .03, (.02, .12), -.12, .12, .0042)},
    "star": {"star_grip": (star_grip, -.035, .035, .035, -.20, .17, .0033), "star_iron": (star_iron, -.04, .04, .04, -.27, .23, .0033), "star_link": (star_link, -.045, .045, .018, -.075, .075, .0028), "star_ball": (star_ball, -.16, .16, .16, -.03, .34, .0048), "star_spike": (star_spike, -.26, .26, .26, -.08, .45, .0048)},
    "fire": {"fire_blade": (fire_blade, -.12, .12, .02, .05, 1.07, .0036), "fire_core": (fire_core, -.06, .06, .02, .10, .97, .003), "fire_guard": (fire_guard, -.21, .21, .03, -.16, .22, .0034), "fire_gem": (fire_gem, -.03, .03, .032, -.22, .12, .003), "fire_grip": (fire_grip, -.03, .03, .03, -.15, .085, .003)},
    "ice": {"ice_blade": (ice_blade, -.10, .10, .042, .08, 1.088, .0036), "ice_vein": (ice_vein, -.07, .07, .04, .12, .99, .003), "ice_guard": (ice_guard, -.18, .18, .05, -.24, .21, .0034), "ice_band": (ice_band, -.035, .035, .035, -.14, .075, .003), "ice_grip": (ice_grip, -.03, .03, .03, -.14, .075, .003)},
    "volt": {"volt_blade": (volt_blade, -.10, .11, .02, .08, 1.14, .0036), "volt_core": (volt_core, -.08, .09, .02, .10, 1.10, .003), "volt_guard": (volt_guard, -.17, .17, .03, -.15, .23, .0034), "volt_orb": (volt_orb, -.14, .14, .035, -.20, .24, .0032), "volt_grip": (volt_grip, -.03, .03, .03, -.14, .08, .003)},
    "leaf": {"leaf_blade": (leaf_blade, -.13, .13, .018, .06, 1.09, .0036), "leaf_vein": (leaf_vein, -.12, .12, .018, .08, 1.05, .0028), "leaf_guard": (leaf_guard, -.19, .19, .014, -.01, .16, .003), "leaf_petal": (leaf_petal, -.07, .07, .04, .01, .15, .0028), "leaf_heart": (leaf_heart, -.02, .02, .045, .06, .105, .0026), "leaf_wood": (leaf_wood, -.035, .035, .035, -.19, .10, .0032), "leaf_vine": (leaf_vine, -.032, .032, .032, -.14, .075, .0028)},
    "rock": {"rock_blade": (rock_blade, -.13, .13, .05, .11, 1.12, .0044), "rock_rune": (rock_rune, -.06, .06, .05, .23, .97, .0032), "rock_gold": (rock_gold, -.14, .14, .05, -.23, .21, .0038), "rock_gem": (rock_gem, -.025, .025, .04, -.21, .12, .003), "rock_grip": (rock_grip, -.03, .03, .03, -.19, .09, .003)}}
# What the left hand wears: all of it, or (the pair) a second copy in the mirror.
LEFT = {"bow_stave", "bow_rings", "bow_cloth", "bow_string", "bow_gourd", "bow_mark", "bow_vine", "bow_leaf", "bow_petal", "bow_heart", "shield_field", "shield_pale", "shield_rim", "shield_mark", "shield_strap"}
PAIR = {*PARTS["knife"]}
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

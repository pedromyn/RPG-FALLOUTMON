"""Sculpts the swords of Acts 3 and 4, one for each city from Kyoto on. They bind to the hand like those in arms_act2.py.

mend: porcelain that broke and was mended with gold (Kyoto). scales: the judge's sword, with its scales for a guard (Berlin). tower: a tower with a smaller sword in its door (Severity).
koi: a blade of light out of a koi's mouth (Mercy). puzzle: blocks that slid out of line (Hong Kong). quill: a feather, an open book and an inkwell (Cairo). crown: ten pieces of the broken Crown round a line of light (the impossible city).
Run it to write all, or name the swords to look at: python tools/sculpt/arms_late.py koi quill (writes only those).
"""
import sys
from multiprocessing import Pool
from arms_act2 import *

def seg(x, z, a, b):
    """Distance to a line in the plane of the blade, and how far along it."""
    ex, ez = b[0] - a[0], b[1] - a[1]; t = np.clip(((x - a[0]) * ex + (z - a[1]) * ez) / (ex * ex + ez * ez), 0, 1); return np.hypot(x - a[0] - ex * t, z - a[1] - ez * t), t
def turn(x, z, a, cx=0., cz=0.):
    c, s = np.cos(a), np.sin(a); return c * (x - cx) + s * (z - cz), -s * (x - cx) + c * (z - cz)
def blk(x, y, z, hx, hy, hz, r=.004):
    q = np.stack([np.abs(x) - hx + r, np.abs(y) - hy + r, np.abs(z) - hz + r], -1); return L(np.maximum(q, 0)) + np.minimum(q.max(-1), 0) - r
def knob(p, z, r, h): return smax(np.hypot(p[..., 0], p[..., 1]) - r, np.abs(p[..., 2] - z) - h, .005)

# ---- mended with gold (Kyoto) ------------------------------------------
CRACKS = [((-.09, .30), (.07, .36)), ((-.09, .53), (.09, .47)), ((.0, .50), (.05, .68)), ((-.14, .72), (.05, .66)), ((-.15, .86), (.02, .90)), ((-.055, .695), (-.05, .88)), ((-.03, .33), (-.045, .51))]
def mend_line(z): t = np.clip((z - .07) / 1.0, 0, 1.1); return -.125 * t * t                    # the blade bends to one side
def mend_shape(x, z):
    q = x - mend_line(z); w = .037 - .006 * np.clip(z, 0, 1)
    return np.maximum(np.maximum(np.abs(q) - w, .06 - z), (z - 1.06 - q * .95) * .72), q
def mend_seams(x, z, wide):
    d = 9.
    for k, (a, b) in enumerate(CRACKS): s, t = seg(x, z + .007 * np.sin(x * 130 + k * 2), a, b); d = np.minimum(d, s - wide)
    return d
def mend_blade(p):
    x, y, z = xyz(p); s, q = mend_shape(x, z); w = np.clip((q + .034) / .068, 0, 1); d = np.maximum(s, np.abs(y) - (.0025 + .0095 * np.minimum(1, (1 - w) * 2.2)))    # thick at its back, thin at its edge
    return np.maximum(d, -np.maximum(mend_seams(x, z, .0032), .0045 - np.abs(y))) * .7
def mend_gold(p):
    x, y, z = xyz(p); s, q = mend_shape(x, z); d = np.maximum(np.maximum(mend_seams(x, z, .0058), s - .0015), np.abs(y) - .0142)
    chip = np.maximum(np.maximum(s - .001, np.hypot(q - .040, (z - .59) * .8) - .030), np.abs(y) - .0085)         # a piece that was never found
    d = np.minimum(d, chip); r = np.hypot(x, y * 1.15); a = np.arctan2(y * 1.15, x)                                 # the guard is a flower with five petals
    guard = smax(r - .060 - .014 * np.abs(np.cos(a * 2.5)), np.abs(z - .055) - .0075, .005); holes = np.hypot(r - .047, .047 * (np.mod(a * 5 / np.pi / 2 + .5, 1) - .5) * 2 * np.pi / 5) - .0085
    d = np.minimum(d, np.maximum(guard, -holes)); d = np.minimum(d, knob(p, .073, .024, .013)); return np.minimum(d, np.minimum(knob(p, -.185, .0235, .014), knob(p, .030, .0225, .007))) * .7
def mend_grip(p): x, y, z = xyz(p); return np.maximum(np.hypot(x, y * 1.2) - .0190, band(z, -.18, .035)) * .9
def mend_cord(p):
    """The wrapping crosses over itself and leaves diamonds."""
    x, y, z = xyz(p); r = np.hypot(x, y * 1.2); a = np.arctan2(y * 1.2, x); d = 9.
    for s in (-1, 1): d = np.minimum(d, np.hypot(r - .0195, (np.mod(s * a * 2 + z * 118 + np.pi, 2 * np.pi) - np.pi) * .0072) - .0066)
    d = np.maximum(d, band(z, -.17, .022)) * .55
    for k, (bx, bz) in enumerate(((.060, -.275), (.082, -.245))):
        d = np.minimum(d, cap(p, (.0, .0, -.192), (bx, .004, bz), .0036)); d = np.minimum(d, cap(p, (bx, .004, bz), (bx + .006, .004, bz - .075), .0085, .0135) + .0016 * np.sin(x * 900))
    return d * .85

# ---- the judge's sword (Berlin) ----------------------------------------
BEAM = .085; TILT = .16; ARM = .200
def sc_shape(x, z): return np.maximum(np.maximum(np.abs(x) - .066 - .010 * np.clip(z, 0, 1), band(z, .10, 1.02)), (np.abs(x) + np.abs(z - .56) - .50) * .70)
def scales_blade(p):
    x, y, z = xyz(p); s = sc_shape(x, z); d = np.maximum(s, np.abs(y) - np.clip(.0035 - s * .42, .0035, .0125)); pit = np.maximum(np.abs(x) - .024, np.abs(z - .79) - .024)     # a block is cut out
    groove = np.maximum(np.maximum(np.abs(np.abs(x) - .018) - .0038, band(z, .17, .50)), .0105 - np.abs(y)); return np.maximum(np.maximum(d, -pit), -groove) * .8
def scales_cut(p):
    """The block that was cut out, pulled up out of its pit, and the rim of the pit."""
    x, y, z = xyz(p); pit = np.maximum(np.abs(x) - .024, np.abs(z - .79) - .024); d = np.maximum(np.abs(pit - .003) - .0034, np.abs(y) - .0168)
    u, v = turn(x, z, .35, .0, .80); return np.minimum(d, blk(u, y, v, .0125, .0125, .0125, .002)) * .8
def scales_edge(p):
    """Ground steel along both edges, and the scale cut into the blade."""
    x, y, z = xyz(p); s = sc_shape(x, z); d = np.maximum(np.maximum(s, -s - .016), np.abs(y) - np.clip(.0048 - s * .42, .0045, .0125)); mark = np.abs(np.abs(x) - .046)
    for k in range(9): c = .19 + k * .038; d = np.minimum(d, np.maximum(np.maximum(np.abs(z - c) - .0022, np.abs(np.abs(x) - .042 + .004 * (k % 3 == 0)) - .008 - .004 * (k % 3 == 0)), np.abs(y) - .0140))
    return d * .8
def end(s): return s * ARM * np.cos(TILT), BEAM + s * ARM * np.sin(TILT)
PAN = (.115, .145)                                                                             # how far down each pan hangs
def scales_brass(p):
    x, y, z = xyz(p); a, b = end(-1), end(1); d = np.minimum(cap(p, (a[0], 0, a[1]), (0, 0, BEAM), .0075, .0145), cap(p, (b[0], 0, b[1]), (0, 0, BEAM), .0075, .0145))
    d = np.minimum(d, smax(np.hypot(x, z - BEAM) - .036, np.abs(y) - .0215, .006)); d = np.minimum(d, knob(p, -.195, .027, .015)); d = np.minimum(d, ell(p, (0, 0, -.222), (.017, .017, .022)))
    for (ex, ez), low in ((a, PAN[0]), (b, PAN[1])):
        d = np.minimum(d, pin(p, ex, 0, ez, .0125)); r = np.hypot(x - ex, y); h = z - (ez - low); bowl = np.maximum(np.abs(np.hypot(r, h - .030) - .062) - .0036, h - .004); d = np.minimum(d, bowl); d = np.minimum(d, np.hypot(r - .0553, h - .004) - .0044)
    return d * .85
def scales_chain(p):
    x, y, z = xyz(p); d = 9.
    for (ex, ez), low in ((end(-1), PAN[0]), (end(1), PAN[1])):
        for k in range(3): g = k * 2.0944 + .5; d = np.minimum(d, cap(p, (ex, 0, ez - .008), (ex + .055 * np.cos(g), .055 * np.sin(g), ez - low + .004), .0028) - .0010 * np.sin(z * 520))
    return d * .85
def scales_town(p):
    """What is weighed: a block of houses on one side, a feather's weight of light on the other."""
    x, y, z = xyz(p); ex, ez = end(-1); h = z - (ez - PAN[0]); d = 9.
    for a, b, w, t in ((-.017, .006, .013, .034), (.012, -.012, .012, .050), (.014, .016, .011, .026)):
        q = np.abs(x - ex - a); d = np.minimum(d, np.maximum(np.maximum(q - w, np.abs(y - b) - w), np.maximum(-.028 - h, q * .7 + (h - t) * .7)))
    return d * .9
def scales_light(p): ex, ez = end(1); return np.minimum(pin(p, ex, 0, ez - PAN[1] + .004, .020), np.minimum(ell(p, (0, 0, BEAM), (.016, .0255, .016)), 9.))
def scales_cloth(p):
    """The blindfold, tied round the blade, with two loose ends."""
    x, y, z = xyz(p); w = z - .60 - .10 * x; fold = .0022 * np.sin(w * 260); d = np.maximum(np.maximum(np.abs(x) - .0800, np.abs(y) - .0195 - fold), np.abs(w) - .036)
    d = np.minimum(d, ell(p, (.082, 0, .608), (.017, .020, .022)))
    for k, (dz, l) in enumerate(((-.62, .20), (-.20, .17))):
        u = (x - .086); t = np.clip(u / l, 0, 1); d = np.minimum(d, np.maximum(np.maximum(np.abs(z - .605 - dz * u - .012 * np.sin(u * 38 + k)) - .010 - .011 * t, np.abs(y - .010 * np.sin(u * 30 + k * 2)) - .0034), np.maximum(-u, u - l + np.abs(z - .605 - dz * u) * .6)) * .7)
    return d * .7
def scales_grip(p): return grip_(p, -.18, .062, .0195, 105)

# ---- a tower with a sword in its door (Severity) -----------------------
def tw_half(z): return .083 - .030 * np.clip((z - .1) / .72, 0, 1) - .010 * (z > .42) - .008 * (z > .66)
def arch(x, z, w, z0, z1): return np.maximum(np.maximum(np.abs(x) - w, z0 - z), (np.hypot(np.abs(x) + w * .9, np.maximum(z - z1, 0)) - w * 1.9) * (z > z1) + (np.abs(x) - w) * (z <= z1))
def tw_shape(x, z): return np.maximum(np.maximum(np.abs(x) - tw_half(z), .10 - z), (z - 1.12 + np.abs(x) * 5.2) * .19)
def tower_stone(p):
    x, y, z = xyz(p); s = tw_shape(x, z); d = np.maximum(s, np.abs(y) - np.clip(.006 - s * .75, .006, .0265 - .009 * np.clip(z, 0, 1)))
    d = np.maximum(d, -arch(x, z, .034, .13, .36)); rib = np.maximum(np.maximum(np.abs(np.abs(x) - tw_half(z) * .60) - .0045, band(z, .42, .93 - 0 * x)), np.abs(y) - .0245 + .006 * z); d = np.minimum(d, rib)
    for zz in (.42, .66): d = np.minimum(d, np.maximum(np.maximum(np.abs(x) - tw_half(zz - .01) - .006, np.abs(z - zz) - .009), np.abs(y) - .0245 + .006 * zz))
    for s_ in (-1, 1):                                                                       # pinnacles on its shoulders
        for zz, w in ((.42, tw_half(.41)), (.66, tw_half(.65))): q = np.hypot(x - s_ * (w - .004), y); d = np.minimum(d, np.maximum(q - np.clip((zz + .075 - z) * .17, 0, .0105), zz - z))
    return d * .75
def tower_frame(p):
    x, y, z = xyz(p); a = arch(x, z, .034, .13, .36); d = np.maximum(np.maximum(np.abs(a - .004) - .0052, .128 - z), np.abs(y) - .0315); b = arch(x, z, .046, .13, .37)
    return np.minimum(d, np.maximum(np.maximum(np.abs(b - .006) - .0032, .128 - z), np.abs(y) - .0285)) * .75
def tower_light(p):
    """Its windows, on both sides."""
    x, y, z = xyz(p); d = 9.
    for k in range(17):
        c = .455 + k * .029; w = tw_half(c)
        if abs(c - .66) < .017: continue
        for m in (-.34, 0., .34):
            if (k * 7 + int(m * 10) * 3) % 5 == 0: continue
            d = np.minimum(d, np.maximum(np.abs(x - m * w) - .0046, np.abs(z - c) - .0085))
    for c in (.17, .21, .25, .29, .33):
        for s in (-1, 1): d = np.minimum(d, np.maximum(np.abs(x - s * .0625) - .0042, np.abs(z - c) - .010))
    s = tw_shape(x, z); return np.maximum(np.maximum(d, s + .006), np.abs(y) - np.clip(.0085 - s * .75, .006, .0290 - .009 * np.clip(z, 0, 1))) * .7
def tower_inner(p):
    x, y, z = xyz(p); d = np.maximum((np.abs(x) - np.minimum(.0125, (.375 - z) * .32)) * .9, np.maximum(.19 - z, np.abs(y) - .0065)); d = np.minimum(d, blk(x, y, z - .190, .026, .008, .006, .003))
    return np.minimum(d, np.maximum(np.hypot(x, y) - .0062, band(z, .128, .19)))
def tower_cloak(p):
    """The shoulders of a cloak, which fall over the hand."""
    q = sx(p); x, y, z = xyz(q); d = 9.
    for k in range(5):
        a = (.018 + .026 * k, .118 - .006 * k); b = (.050 + .036 * k, .030 - .024 * k + .012 * (k % 2)); s, t = seg(x, z, a, b); d = smin(d, np.hypot(s, np.maximum(np.abs(y) - .010 - .010 * t, 0)) - (.0165 - .010 * t), .006)
    return np.minimum(d, box(p, (0, 0, .100), (.050, .034, .020), .010)) * .8
def tower_iron(p): return np.minimum(np.minimum(knob(p, -.185, .026, .010), knob(p, .060, .025, .008)), np.maximum(np.maximum(np.hypot(p[..., 0], p[..., 1]) - np.clip((p[..., 2] + .262) * .42, 0, .024), -.262 - p[..., 2]), p[..., 2] + .195)) * .85
def tower_grip(p): return grip_(p, -.175, .055, .0200, 95)

# ---- out of a koi's mouth (Mercy) --------------------------------------
def koi_line(z): t = np.clip((z - .10) / 1.0, 0, 1.1); return .070 * np.sin(t * 4.4) * t ** .8
def koi_shape(x, z):
    t = np.clip((z - .13) / .95, 0, 1); q = x - koi_line(z); w = (.019 + .033 * np.clip(np.sin(np.pi * np.clip(t * .92 + .10, 0, 1)), 0, 1) ** .9) * (1 - t ** 5); return (np.abs(q) - w - .0035 * np.sin(z * 48 - np.abs(q) * 40)) * .8, q, t
def koi_blade(p): x, y, z = xyz(p); s, q, t = koi_shape(x, z); return plate(np.maximum(s, band(z, .12, 1.085)), y, .0110, .35)
def koi_flow(p):
    """Currents that run up the blade."""
    x, y, z = xyz(p); s, q, t = koi_shape(x, z); d = 9.
    for k in (-1, 0, 1): d = np.minimum(d, np.abs(q - k * .017 * (1 - t) - .006 * np.sin(z * 26 + k * 2.1)) - .0030 * (1 - t * .6))
    return np.maximum(np.maximum(np.maximum(d, s + .007), band(z, .15, 1.02 )), np.abs(y) - .0130) * .7
DROPS = ((.080, .34, .0125), (-.052, .47, .010), (.092, .60, .0095), (.030, .80, .0105), (-.105, .74, .0085), (-.030, 1.00, .0075), (.118, .43, .0065))
def koi_drop(p):
    x, y, z = xyz(p); d = 9.
    for a, b, r in DROPS: d = smin(d, np.minimum(pin(p, a, 0, b, r), cap(p, (a, 0, b), (a, 0, b + r * 2.5), r * .8, .001)), .002)
    return d
def koi_body_(p):
    x, y, z = xyz(p); t = np.clip((z + .20) / .35, 0, 1); r = .0175 + .0265 * np.sin(np.pi * np.clip((t - .30) / .86, 0, 1)) ** 1.2 * (t > .30); d = (np.hypot(x, y * 1.12) - r) * .8
    d = np.maximum(d, band(z, -.21, .158)); mouth = np.hypot(np.hypot(x, y * 1.12), (z - .168) * .9) - .026; return np.maximum(d, -mouth), t
def koi_body(p):
    d, t = koi_body_(p); x, y, z = xyz(p); d = np.minimum(d, np.hypot(np.hypot(x, y * 1.12) - .0245, z - .150) - .0062)          # its lips
    for s in (-1, 1): d = np.minimum(d, cap(p, (s * .024, 0, .150), (s * .052, 0, .178), .0036, .0012))                        # and whiskers
    a = np.arctan2(y, x); u = z * 62; v = a * 5 / np.pi * 1.0; scale = .0016 * np.abs(np.sin((u + v) * np.pi / 1.) * np.sin((u - v) * np.pi / 1.)); return d - scale * (z < .085)
def koi_patch(p):
    d, t = koi_body_(p); x, y, z = xyz(p); m = np.sin(x * 60 + z * 34 + 1.2) + np.sin(y * 70 - z * 47) * .8; return np.maximum(d - .0022, (.42 - m) * .012) * .8
def fin(x, z, a, b, wide, rays=9):
    s, t = seg(x, z, a, b); ex, ez = b[0] - a[0], b[1] - a[1]; l = np.hypot(ex, ez); u = ((x - a[0]) * ex + (z - a[1]) * ez) / l; v = (-(x - a[0]) * ez + (z - a[1]) * ex) / l; q = np.clip(u / l, 0, 1)
    end_ = u - l * (1 - .16 * np.abs(np.sin(v / np.maximum(wide * q, .004) * rays * .5))); return np.maximum(np.maximum(np.abs(v) - .006 - wide * q ** .8, end_), -u) * .75, v / np.maximum(.006 + wide * q, .004)
def koi_fin(p):
    x, y, z = xyz(p); q = np.abs(x); d = 9.
    for a, b, w in (((.030, .085), (.155, .020), .040), ((.012, -.185), (.075, -.315), .036), ((.020, -.03), (.056, -.075), .014)):
        s, v = fin(q, z, a, b, w); d = np.minimum(d, np.maximum(s, np.abs(y) - .0045 - .0016 * np.sin(v * 14)))
    return d * .8
def koi_eye(p): x, y, z = xyz(p); return np.sqrt((x - .0) ** 2 * 1. + (np.abs(y) - .0335) ** 2 + (z - .108) ** 2) - .0085
def koi_band(p): return np.minimum(knob(p, -.150, .0225, .007), knob(p, -.045, .0245, .005))

# ---- blocks that slid out of line (Hong Kong) --------------------------
S = .070                                                                                       # half a block; how far each slid, how far it turned, its look
BLOCKS = [(.000, .00, 0), (.034, .14, 1), (-.026, -.30, 2), (.006, .60, 0), (.042, .10, 2), (-.028, -.18, 1), (.004, .42, 0)]
def block_(p, k):
    x, y, z = xyz(p); dx, a, _ = BLOCKS[k]; c = .185 + k * .121; h = S * (1 - .055 * k); u, w = turn(x, y, a, dx); return u, w, z - c, h
def puzzle_of(p, look):
    d = 9.
    for k, b in enumerate(BLOCKS):
        if b[2] != look: continue
        u, w, v, h = block_(p, k); s = blk(u, w, v, h, h * .50, .0545, .006)
        line = np.minimum(np.abs(np.abs(u) - h / 3), np.abs(np.abs(v) - .0545 / 3)); d = np.minimum(d, np.maximum(s, -np.maximum(line - .0026, h * .50 - .0045 - np.abs(w))))      # each is a small puzzle of its own
    return d * .85
def puzzle_red(p): return puzzle_of(p, 0)
def puzzle_jade(p): return puzzle_of(p, 1)
def puzzle_pale(p): return puzzle_of(p, 2)
def puzzle_tip(p):
    x, y, z = xyz(p); u, w = turn(x, y, -.15, .012); v = z - .98; return np.maximum(np.maximum(np.abs(u) - np.minimum(.046, (.150 - v) * .33), np.abs(w) - np.minimum(.022, (.150 - v) * .17)), -v) * .85
def puzzle_core(p): x, y, z = xyz(p); return np.maximum(np.maximum(np.abs(x) - .020, np.abs(y) - .011), band(z, .10, .99))
def puzzle_neon(p):
    """Signs on some of the blocks."""
    d = 9.
    for k, kind in ((0, 0), (1, 1), (3, 2), (4, 0), (6, 1)):
        u, w, v, h = block_(p, k); a, b = np.abs(u), np.abs(v)
        m = [np.abs(np.maximum(a, b) - .022), np.minimum(np.maximum(np.abs(a - .013), b - .024), np.maximum(b, a - .024)), np.abs(np.hypot(u, v) - .021)][kind]; d = np.minimum(d, np.maximum(m - .0034, np.abs(np.abs(w) - h * .50) - .0036))
    return d * .85
def puzzle_gold(p):
    x, y, z = xyz(p); q = np.abs(x); d = 9.                                                        # a roof with raised corners for a guard
    up = .072 + 1.6 * np.maximum(q - .05, 0) ** 2; d = np.maximum(np.maximum(np.abs(z - up) - .0085, q - .150), np.abs(y) - .036 + .05 * q) * .8
    d = np.minimum(d, blk(x, y, z - .098, .040, .028, .018, .004)); d = np.minimum(d, pin(p, .150, 0, .088, .0105)); d = np.minimum(d, pin(p, -.150, 0, .088, .0105)); d = np.minimum(d, blk(x, y, z + .165, .022, .022, .008, .003))
    for s in (-1, 1): d = np.minimum(d, cap(p, (s * .128, 0, .075), (s * .128, 0, .035), .0020))
    return d
def puzzle_lamp(p):
    x, y, z = xyz(p); r = np.hypot(np.abs(x) - .128, y); a = np.arctan2(y, np.abs(x) - .128); return (np.hypot(r, (z - .008) * .85) - .0265 + .0014 * np.cos(a * 8)) * .85
def puzzle_cube(p): x, y, z = xyz(p); u, w = turn(x, y, .5); return blk(u, w, z + .200, .024, .024, .024, .004)
def puzzle_grip(p): return grip_(p, -.158, .062, .0185, 110)

# ---- a feather, a book, an inkwell (Cairo) -----------------------------
def quill_line(z): t = np.clip((z - .10) / 1.0, -.1, 1.1); return .085 * t * t - .015 * t
def quill_shape(x, z):
    t = np.clip((z - .15) / .84, 0, 1); q = x - quill_line(z); w = np.where(q < 0, .083, .046) * np.clip(np.sin(np.pi * np.clip(t * .90 + .07, 0, 1)), 0, 1) ** .55
    slope = z - np.abs(q) * 1.25; s = np.abs(q) - w; cut = 9.
    for c, side, deep in ((.30, -1, .045), (.52, 1, .020), (.60, -1, .050), (.79, -1, .035), (.74, 1, .022)): cut = np.minimum(cut, np.maximum(np.abs(slope - c) - .30 * np.clip(np.abs(q) - (w - deep), 0, 1), -q * side))      # where the barbs came apart
    return np.maximum(np.maximum(s, -cut + .0005), band(z, .145, 1.0)) * .75, q, slope, t
def quill_vane(p):
    x, y, z = xyz(p); s, q, slope, t = quill_shape(x, z); return np.maximum(s, np.abs(y + .10 * q * q * 10 * .25) - np.clip(.0030 - s * .16, .003, .0105) - .0011 * np.sin(slope * 330)) * .75
def quill_ink(p):
    """Ink has climbed into the end of the feather, in fingers."""
    x, y, z = xyz(p); s, q, slope, t = quill_shape(x, z); m = .735 + .050 * np.sin(q * 95) + .022 * np.sin(q * 210 + 1) - z; return np.maximum(np.maximum(s - .0016, m * .30), np.abs(y + .025 * q * q * 10) - np.clip(.0050 - s * .16, .005, .0125)) * .75
def quill_shaft(p):
    x, y, z = xyz(p); t = np.clip((z - .05) / 1.0, 0, 1); d = np.maximum(np.hypot(x - quill_line(z), y) - (.0135 - .0085 * t), band(z, .05, 1.0)); n = z - .985; a = x - quill_line(z)
    nib = np.maximum(np.maximum(np.abs(a) - np.where(n < .045, .010 + n * .32, .0245 - (n - .045) * .245), np.abs(y) - .0068 + .035 * np.maximum(n, 0)), np.maximum(-n, n - .143)); nib = np.maximum(nib, -np.minimum(np.hypot(a, n - .055) - .0060, np.maximum(np.abs(a) - .0013, .055 - n)))
    return np.minimum(d, nib) * .8
def page(x, z, lift):
    """An open book seen from its foot: pages rise from the middle and fall again."""
    return .062 + lift + .055 * np.sin(np.clip(x / .165, 0, 1) ** .62 * np.pi) - .10 * x
def quill_page(p):
    q = sx(p); x, y, z = xyz(q); d = np.maximum(np.maximum(np.abs(z - page(x, z, .008)) - .0135, x - .160), np.abs(y) - .043) * .6; cuts = np.abs(np.mod(z - page(x, z, .008), .0054) - .0027) - .0007
    return np.maximum(d, -np.maximum(cuts, .0405 - np.abs(y)))
def quill_cover(p):
    q = sx(p); x, y, z = xyz(q); d = np.maximum(np.maximum(np.abs(z - page(x, z, -.0125)) - .0065, x - .172), np.abs(y) - .049) * .6; return np.minimum(d, box(p, (0, 0, .045), (.020, .049, .017), .006))
def quill_gold(p):
    x, y, z = xyz(p); q = np.abs(x); d = np.maximum(np.maximum(np.abs(z - page(q, z, -.0125)) - .0088, np.abs(q - .160) - .014), np.abs(np.abs(y) - .040) - .011) * .6
    d = np.minimum(d, np.minimum(knob(p, .090, .0215, .012), knob(p, .020, .0235, .007))); return np.minimum(d, np.minimum(knob(p, -.158, .0235, .007), knob(p, -.243, .024, .006)))
def quill_well(p): r = np.hypot(p[..., 0], p[..., 1]); z = p[..., 2]; return np.maximum(smax(r - .037, np.abs(z + .203) - .030, .014), -9.)
def quill_star(p):
    """Letters of light on the open pages."""
    q = sx(p); x, y, z = xyz(q); d = 9.
    for k in range(4): d = np.minimum(d, np.maximum(np.abs(y - .027 + .018 * k) - .0034, np.abs(x - .088) - .044 + .010 * (k % 3)))
    return np.maximum(np.maximum(d, np.abs(z - page(x, z, .0225)) - .0024), .010 - np.abs(np.mod(x, .023) - .0115) * -9. - .0135) * .6
def quill_grip(p): return grip_(p, -.150, .020, .0185, 105)

# ---- ten pieces of the Crown (the impossible city) ---------------------
SHARDS = [((-.030, .235), [(-.052, -.075), (.022, -.070), (.030, .040), (-.012, .078), (-.050, .030)], .05), ((.040, .275), [(-.024, -.085), (.030, -.060), (.036, .050), (.002, .085), (-.022, .020)], -.10), ((-.040, .400), [(-.036, -.060), (.022, -.040), (.030, .050), (-.030, .075)], .08), ((.030, .440), [(-.026, -.055), (.038, -.045), (.032, .070), (-.012, .050)], -.05), ((-.034, .555), [(-.034, -.055), (.026, -.062), (.018, .058), (-.026, .072)], .06),
    ((.030, .600), [(-.024, -.070), (.034, -.050), (.024, .068), (-.020, .040)], -.12), ((-.026, .705), [(-.030, -.060), (.018, -.070), (.016, .060), (-.018, .070)], .05), ((.026, .755), [(-.020, -.070), (.028, -.056), (.014, .066), (-.016, .050)], -.06)]
def crown_shape(x, z, grow=0.):
    d = 9.
    for (cx, cz), pts, a in SHARDS: u, v = turn(x, z, a, cx * 1.12, cz); d = np.minimum(d, poly(u, v, pts) + .004 - grow)
    u, v = turn(x, z, .04, .000, .905); return np.minimum(d, poly(u, v, [(-.030, -.055), (.004, -.075), (.030, -.045), (.016, .070), (-.002, .175), (-.018, .060)]) - grow)
def crown_stone(p): x, y, z = xyz(p); s = crown_shape(x, z); return np.maximum(s, np.abs(y) - np.clip(.003 - s * .62, .003, .0165)) * .8
def crown_line(p): x, y, z = xyz(p); return np.maximum(np.hypot(x, y) - .0072 * (1 - np.clip(z - .2, 0, 1) * .5), band(z, .16, .965))
RING = .118; RR = .062                                                                         # the empty circle
def crown_gold(p):
    x, y, z = xyz(p); a = np.arctan2(x, z - RING); r = np.hypot(x, z - RING); d = np.maximum(np.hypot(r - RR - .012, y * .8) - .0088, .055 - np.abs(np.mod(a / (2 * np.pi) * 5 + .30, 1) - .5) * .35 * 1.) * .8         # broken in places
    for k, l in ((-2, .070), (-1, .098), (1, .098), (2, .070)):
        g = k * .62; c, s = np.cos(g), np.sin(g); u, v = x * c - (z - RING) * s, x * s + (z - RING) * c; w = v - RR - .010 - .008 * (k % 2); d = np.minimum(d, np.maximum(np.maximum(np.abs(u) - np.maximum(.0165 * (1 - w / l), 0) - .0015, np.abs(y) - .0095 + .05 * w), np.maximum(-w, w - l)) * .8); d = np.minimum(d, L(np.stack([u, y, v - RR - .020 - .008 * (k % 2) - l], -1)) - .0078)
    d = np.minimum(d, knob(p, .044, .024, .008)); return np.minimum(d, knob(p, -.178, .0245, .009))
def crown_halo(p): x, y, z = xyz(p); return np.hypot(np.hypot(x, z - RING) - RR + .004, y) - .0050
def crown_veil(p):
    """A piece of the sheet, tied under the ring."""
    x, y, z = xyz(p); d = np.maximum(np.abs(np.hypot(x, y) - .0225) - .0048 - .0012 * np.sin(z * 240), band(z, -.005, .036))
    for k, (a, l, w) in enumerate(((-.62, .25, .020), (-.95, .19, .016))):
        c, s = np.cos(a), np.sin(a); u, v = x * c + (z - .010) * s, -x * s + (z - .010) * c; t = np.clip(u / l, 0, 1); d = np.minimum(d, np.maximum(np.maximum(np.abs(v - .016 * np.sin(u * 26 + k)) - .007 - w * t, np.abs(y - .013 * np.sin(u * 22 + v * 60 + k * 2)) - .0036), np.maximum(-u, u - l + .02 * np.sin(v * 220))) * .7)
    return d * .75
def crown_grip(p): return grip_(p, -.170, .040, .0185, 90)
def crown_tear(p): return smin(pin(p, 0, 0, -.222, .0235), cap(p, (0, 0, -.222), (0, 0, -.186), .019, .006), .01)

PARTS = {
    "mend": {"mend_blade": (mend_blade, -.19, .06, .02, .05, 1.10, .0034), "mend_gold": (mend_gold, -.17, .09, .085, -.21, .98, .0032), "mend_grip": (mend_grip, -.03, .03, .03, -.19, .045, .003), "mend_cord": (mend_cord, -.035, .115, .035, -.345, .035, .0028)},
    "scales": {"scales_blade": (scales_blade, -.09, .09, .022, .085, 1.04, .0036), "scales_edge": (scales_edge, -.09, .09, .022, .085, 1.04, .0032), "scales_cut": (scales_cut, -.04, .04, .025, .75, .84, .0024), "scales_brass": (scales_brass, -.275, .275, .075, -.26, .14, .0033), "scales_chain": (scales_chain, -.27, .27, .065, -.09, .13, .0024), "scales_town": (scales_town, -.245, -.15, .04, -.10, .02, .0026), "scales_light": (scales_light, -.03, .23, .035, -.06, .12, .003), "scales_cloth": (scales_cloth, -.095, .31, .035, .40, .69, .0034), "scales_grip": (scales_grip, -.03, .03, .03, -.20, .08, .003)},
    "tower": {"tower_stone": (tower_stone, -.10, .10, .035, .085, 1.14, .0034), "tower_frame": (tower_frame, -.07, .07, .04, .12, .46, .003), "tower_light": (tower_light, -.08, .08, .034, .14, .96, .0027), "tower_inner": (tower_inner, -.035, .035, .015, .12, .39, .0026), "tower_cloak": (tower_cloak, -.22, .22, .045, -.10, .15, .0034), "tower_iron": (tower_iron, -.035, .035, .035, -.27, .08, .0032), "tower_grip": (tower_grip, -.03, .03, .03, -.19, .07, .003)},
    "koi": {"koi_blade": (koi_blade, -.12, .13, .018, .11, 1.10, .0034), "koi_flow": (koi_flow, -.12, .13, .018, .13, 1.04, .0026), "koi_drop": (koi_drop, -.125, .135, .018, .32, 1.03, .0024), "koi_body": (koi_body, -.06, .06, .05, -.22, .19, .0027), "koi_patch": (koi_patch, -.055, .055, .05, -.22, .17, .0027), "koi_fin": (koi_fin, -.20, .20, .010, -.35, .13, .0028), "koi_eye": (koi_eye, -.015, .015, .05, .09, .125, .002), "koi_band": (koi_band, -.03, .03, .03, -.165, -.03, .0028)},
    "puzzle": {**{n: (f, -.13, .13, .10, .11, .99, .0036) for n, f in (("puzzle_red", puzzle_red), ("puzzle_jade", puzzle_jade), ("puzzle_pale", puzzle_pale))}, "puzzle_tip": (puzzle_tip, -.05, .075, .035, .97, 1.14, .0034), "puzzle_core": (puzzle_core, -.025, .025, .015, .09, 1.0, .004), "puzzle_neon": (puzzle_neon, -.13, .13, .10, .12, .96, .0027), "puzzle_gold": (puzzle_gold, -.17, .17, .042, -.18, .125, .0034), "puzzle_lamp": (puzzle_lamp, -.16, .16, .032, -.03, .045, .003), "puzzle_cube": (puzzle_cube, -.04, .04, .04, -.23, -.17, .003), "puzzle_grip": (puzzle_grip, -.03, .03, .03, -.17, .08, .003)},
    "quill": {"quill_vane": (quill_vane, -.11, .14, .03, .13, 1.01, .0034), "quill_ink": (quill_ink, -.08, .14, .03, .62, 1.01, .0030), "quill_shaft": (quill_shaft, -.03, .13, .02, .04, 1.14, .0028), "quill_page": (quill_page, -.17, .17, .05, .02, .15, .003), "quill_cover": (quill_cover, -.18, .18, .055, .0, .13, .003), "quill_gold": (quill_gold, -.185, .185, .06, -.255, .13, .003), "quill_well": (quill_well, -.045, .045, .045, -.24, -.165, .003), "quill_star": (quill_star, -.15, .15, .045, .06, .16, .0022), "quill_grip": (quill_grip, -.03, .03, .03, -.17, .035, .003)},
    "crown": {"crown_stone": (crown_stone, -.11, .11, .02, .14, 1.09, .0034), "crown_line": (crown_line, -.012, .012, .012, .15, .975, .003), "crown_gold": (crown_gold, -.20, .20, .032, -.195, .32, .0032), "crown_halo": (crown_halo, -.07, .07, .009, .05, .185, .0025), "crown_veil": (crown_veil, -.05, .25, .035, -.24, .05, .0032), "crown_grip": (crown_grip, -.03, .03, .03, -.185, .05, .003), "crown_tear": (crown_tear, -.03, .03, .03, -.25, -.18, .003)}}
def hands(part, v):
    W = np.zeros((len(v), 4), np.float32); W[:, 0] = 1; return np.tile(np.uint8([1, 0, 0, 0]), (len(v), 1)), W
def make(a):
    name, (f, x0, x1, y, z0, z1, h) = a; g = lambda p: f(np.stack(flat(p), -1)).astype(np.float32); return name, thin(g, mesh(g, (BX + x0, Y - y, -z1), (BX + x1, Y + y, -z0), h), .35)

if __name__ == "__main__":
    want = sys.argv[1:] or list(PARTS); jobs = [a for w in want for a in PARTS[w].items()]
    with Pool(4) as pool: done = dict(pool.map(make, jobs, 1))
    for w in want:
        out = {n: done[n] for n in PARTS[w]}; write_glb(OUT / f"arms_{w}.glb", "Weapons", out, HANDS, hands); print(w, sum(len(m[2]) for m in out.values()), "triangles")

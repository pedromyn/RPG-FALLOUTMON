"""Sculpts the swords of Acts 3 and 4, one for each city from Kyoto on. They bind to the hand like those in arms_act2.py.

mend: porcelain that broke and was mended with gold (Kyoto). verdict: a white and a black half that never touch, and a red thread between them (Berlin). beast: a blade with fangs, held by straps and a chain (Severity).
palms: two hands hold a drop of light, and the blade is the drop drawn out long (Mercy). twist: a ribbon that turns, red on one side and green on the other (Hong Kong). night: a sickle of wet ink with a sky in it (Cairo). crown: ten pieces of the broken Crown round a line of light (the impossible city).
Run it to write all, or name the swords to look at: python tools/sculpt/arms_late.py palms night (writes only those).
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

# ---- two verdicts and the thread between them (Berlin) -----------------
def vd_gap(z): return .007 + .016 * np.clip(np.sin(np.pi * np.clip((z - .10) / .84, 0, 1)), 0, 1)
def vd_half(x, z, top, wide, hook):
    """One half of the blade, for x > 0: its inner edge bows away from the other half, its end turns outwards."""
    t = np.clip((z - .10) / (top - .10), 0, 1); lean = hook * t ** 5; q = x - lean; inner = vd_gap(z) * (1 - t ** 6); outer = inner + wide * (.55 + .45 * np.sin(np.pi * np.clip(t * .95 + .12, 0, 1))) * np.clip((1 - t) * 5.5, 0, 1) ** .62
    return np.maximum(np.maximum(inner - q, q - outer) * .82, band(z, .10, top))
def verdict_white(p): x, y, z = xyz(p); return plate(vd_half(x, z, 1.12, .062, .035), y, .0125, .40)
def verdict_black(p): x, y, z = xyz(p); return plate(vd_half(-x, z, .96, .070, .075), y, .0125, .40)
def verdict_thread(p):
    x, y, z = xyz(p); d = np.maximum(np.hypot(x - .0035 * np.sin(z * 31), y) - .0030, band(z, .09, .90)); return np.minimum(d, ell(p, (0, 0, .52), (.0105, .0105, .021)))
def verdict_gold(p):
    x, y, z = xyz(p); d = 9.                                                                    # one arm of the guard points up, the other down
    for s in (-1, 1):
        pts = [(0, .078), (.055, .078 + .012 * s), (.105, .078 + .045 * s), (.128, .078 + .100 * s)]
        for k, (a, b) in enumerate(zip(pts, pts[1:])): d = smin(d, cap(p, (a[0] * s, 0, a[1]), (b[0] * s, 0, b[1]), .0150 - .0042 * k, .0150 - .0042 * (k + 1)), .006)
    d = np.minimum(d, smax(np.hypot(x, z - .082) - .029, np.abs(y) - .0205, .006)); d = np.minimum(d, knob(p, -.165, .0235, .009)); return np.minimum(d, np.hypot(np.hypot(x, z + .208) - .029, y) - .0062)
def vd_grip(p, side):
    """Black and white leather, wound together."""
    x, y, z = xyz(p); a = np.arctan2(y, x) - z * 58; w = np.mod(a + np.pi * side, 2 * np.pi) - np.pi; return np.maximum(np.maximum(np.hypot(x, y) - .0195 - .0022 * np.cos(w), band(z, -.158, .056)), (np.abs(w) - np.pi / 2) * .018) * .75
def verdict_day(p): return vd_grip(p, 0)
def verdict_night(p): return vd_grip(p, 1)

# ---- a beast in chains (Severity) --------------------------------------
def bs_line(z): t = np.clip((z - .10) / .98, 0, 1.1); return .080 * np.sin(t * 2.6) - .135 * t ** 3
def beast_shape(x, z):
    t = np.clip((z - .10) / .98, 0, 1); q = x - bs_line(z); w = .054 * (1 - t ** 3.2) + .004; back = q - w - .016 * (1 - t) * np.maximum(1 - ((z * 11.5) % 1) * 1.5, 0)
    return np.maximum(np.maximum(back, -q - w * .62) * .72, band(z, .10, 1.075)), q, w, t
def beast_hide(p): x, y, z = xyz(p); s, q, w, t = beast_shape(x, z); return np.maximum(s, np.abs(y) - np.clip(.004 - s * .60, .004, .0215 - .010 * t) - .0012 * np.sin(z * 170 + q * 90)) * .75
TEETH = [(.150, .050), (.235, .062), (.325, .056), (.415, .068), (.510, .060), (.600, .064), (.690, .052), (.775, .046), (.850, .036)]
def beast_tooth(p):
    """Fangs along its edge, which bend towards the point."""
    x, y, z = xyz(p); d = 9.
    for c, l in TEETH:
        t0 = (c - .10) / .98; bx = bs_line(c) - (.054 * (1 - t0 ** 3.2) + .004) * .52; u = np.clip((bx - x) / l, 0, 1); mid = c + .62 * l * u ** 2; r = .0225 * (l / .06) * (1 - u) ** .75
        d = np.minimum(d, np.maximum(np.maximum(np.hypot(z - mid, y * 1.9) - r, bx - l - x), x - bx - .012) * .62)
    return d
def beast_gum(p): x, y, z = xyz(p); s, q, w, t = beast_shape(x, z); return np.maximum(np.maximum(np.abs(q + w * .50) - .0062 - .003 * np.sin(z * 70), band(z, .125, .90)), np.abs(y) - .0185 + .010 * t) * .7
def beast_strap(p):
    """What keeps its mouth shut."""
    x, y, z = xyz(p); d = 9.
    for c, a in ((.285, .22), (.560, .10)):
        u, v = turn(x, z, a, bs_line(c) - .008, c); w = .054 * (1 - ((c - .10) / .98) ** 3.2); s = np.maximum(np.maximum(np.abs(u) - w * 1.30 - .012, np.abs(v) - .0135), np.abs(y) - .0265); d = np.minimum(d, s)
    return d * .85
def beast_iron(p):
    x, y, z = xyz(p); d = 9.
    for c, a in ((.285, .22), (.560, .10)):
        u, v = turn(x, z, a, bs_line(c) - .008, c); h = np.abs(y) - .0275; ring = np.abs(np.maximum(np.abs(u - .004) - .017, np.abs(v) - .019)) - .0038; d = np.minimum(d, np.maximum(ring, np.abs(h) - .0040)); d = np.minimum(d, np.maximum(np.maximum(np.abs(v) - .0028, np.abs(u - .004) - .018), np.abs(h) - .0045))
        for k in (-.040, .040): d = np.minimum(d, np.sqrt((u - k) ** 2 + v ** 2 + h ** 2) - .0056)
    r = np.hypot(x, y); a = np.arctan2(y, x)                                                    # a chain goes round the grip and hangs from it
    w = np.mod(a - z * 78 + np.pi, 2 * np.pi) - np.pi; run = a / (2 * np.pi) + z * 14.; link = np.abs(np.sin(run * np.pi * 5)); d = np.minimum(d, np.maximum(np.hypot(r - .0225, w * .0118) - .0040 - .0036 * link, band(z, -.155, .040)) * .6)
    for k in range(6):
        c = np.float32((.016 + .017 * k, 0, -.200 - .021 * k)); q = p - c; u = q[..., 0] * .62 - q[..., 2] * .78; v = q[..., 0] * .78 + q[..., 2] * .62; side = q[..., 1]
        if k % 2: v, side = side, v
        d = np.minimum(d, np.hypot(np.hypot(np.maximum(np.abs(u) - .0085, 0), v) - .0098, side) - .0036)
    return np.minimum(d, knob(p, -.172, .025, .012))
def bs_eye(p): x, y, z = xyz(p); return x, np.abs(y), z - .080
def beast_lid(p):
    """The guard is its brow, with horns, and an eye that is never shut."""
    x, y, z = bs_eye(p); almond = np.maximum(np.hypot(x, z - .040) - .066, np.hypot(x, z + .040) - .066); d = smax(np.hypot(x * .72, z) - .043, y - .0285, .010); d = np.maximum(d, -np.maximum(almond, .0135 - y))
    q = sx(p); pts = [(.030, .078), (.095, .058), (.150, .080), (.172, .140)]
    for k, (a, b) in enumerate(zip(pts, pts[1:])): d = smin(d, cap(q, (a[0], 0, a[1]), (b[0], 0, b[1]), .0215 - .0065 * k, .0215 - .0065 * (k + 1)), .010)
    return d - .0010 * np.sin(q[..., 0] * 210) * (q[..., 0] > .055)
def beast_eye(p): x, y, z = bs_eye(p); return np.sqrt((x * .62) ** 2 + (z * 1.0) ** 2 + ((y - .006) * 1.25) ** 2) - .0215
def beast_slit(p): x, y, z = bs_eye(p); return np.maximum(np.maximum(np.hypot(np.abs(x) + .018, z) - .0235, np.abs(np.sqrt((x * .62) ** 2 + z ** 2 + ((y - .006) * 1.25) ** 2) - .0215) - .0020), -y) * .8
def beast_grip(p): return grip_(p, -.165, .050, .0190, 100)

# ---- two hands that give (Mercy) ---------------------------------------
def pl_wide(z): t = np.clip((z - .15) / .96, 0, 1); return .066 * np.clip(np.sin(np.pi * t ** .80), 0, 1) ** .80, t
def palms_edge(p):
    """The blade is a drop that was drawn out long: only its rim is hard."""
    x, y, z = xyz(p); w, t = pl_wide(z); q = np.abs(x); s = np.maximum(np.maximum(q - w, w - .0190 * (1 - .45 * t) - q) * .85, band(z, .16, 1.105)); return np.maximum(s, np.abs(y) - np.clip(.0025 + (w - q) * .55, .0025, .0095)) * .85
def palms_glass(p): x, y, z = xyz(p); w, t = pl_wide(z); return np.maximum(np.maximum(np.abs(x) - w + .010, np.abs(y) - .0022), band(z, .17, 1.05)) * .85
RISE = ((.300, .000, .0230), (.405, -.018, .0165), (.480, .016, .0185), (.575, -.010, .0140), (.655, .013, .0125), (.735, -.006, .0105), (.810, .006, .0085), (.880, -.002, .0065), (.940, .001, .0045))
def palms_drop(p):
    d = pin(p, 0, 0, .185, .0330)
    for z, x, r in RISE: d = np.minimum(d, smin(pin(p, x, 0, z, r), cap(p, (x, 0, z), (x, 0, z + r * 2.4), r * .72, .0015), .004))
    return d
FINGERS = ((-.034, .072, -.40), (-.012, .088, -.13), (.012, .086, .10), (.034, .068, .36))      # where it starts, how long it is, how it leans
def palms_hand(p):
    x, y, z = xyz(p); q = np.stack([np.where(y > 0, x, -x), np.abs(y), z], -1); d = cap(q, (0, .012, .010), (0, .020, .070), .0190, .0205); d = smin(d, ell(q, (0, .034, .108), (.041, .0150, .040)), .014)
    for a, l, lean in FINGERS:
        u = np.float32((np.sin(lean), 0, np.cos(lean))); k0 = np.float32((a, .042, .132)); k1 = k0 + u * l * .46 + np.float32((0, .006, 0)); k2 = k1 + u * l * .34 + np.float32((-a * .10, -.006, 0)); k3 = k2 + u * l * .28 + np.float32((-a * .22, -.012, 0))
        f = np.minimum(cap(q, k0, k1, .0102, .0090), np.minimum(cap(q, k1, k2, .0090, .0080), cap(q, k2, k3, .0080, .0062))); d = smin(d, f, .005)
    t = np.minimum(cap(q, (.030, .032, .088), (.062, .030, .116), .0120, .0100), cap(q, (.062, .030, .116), (.066, .020, .150), .0098, .0070)); return smin(d, t, .007)
def palms_cuff(p):
    x, y, z = xyz(p); r = np.hypot(x, y); a = np.arctan2(y, x); d = np.maximum(np.abs(r - .0265 - .30 * np.clip(.050 - z, 0, .05) - .003 * np.sin(a * 9)) - .0042, band(z, .000, .058)); return d * .7
def palms_gold(p): return np.minimum(np.minimum(knob(p, .060, .0290, .0055), knob(p, -.160, .0225, .008)), knob(p, -.006, .0230, .0050))
def palms_tear(p): return smin(pin(p, 0, 0, -.212, .0235), cap(p, (0, 0, -.212), (0, 0, -.170), .018, .005), .01)
def palms_grip(p): return grip_(p, -.155, .010, .0180, 100)

# ---- a ribbon with one side (Hong Kong) --------------------------------
def tw_(p):
    """The blade turns as it rises, so red and green take turns at the front."""
    x, y, z = xyz(p); t = np.clip((z - .19) / .90, 0, 1); a = 5.6 * (t - .5 * t * t) + .25; u, v = turn(x, y, a); w = .060 * np.clip(np.sin(np.pi * np.clip(t * .80 + .20, 0, 1)), 0, 1) ** .75; return u, v, z, w, t
def twist_half(p, s):
    u, v, z, w, t = tw_(p); thick = np.clip((w - np.abs(u)) * .40 + .0030, .0030, .0110); return np.maximum(np.maximum(np.maximum(np.abs(u) - w + .0045, v * s - thick), -v * s), band(z, .185, 1.09)) * .70
def twist_red(p): return twist_half(p, 1)
def twist_jade(p): return twist_half(p, -1)
def twist_edge(p): u, v, z, w, t = tw_(p); return np.maximum(np.maximum(np.maximum(np.abs(u) - w, w - .0070 - np.abs(u)), np.abs(v) - .0042), band(z, .180, 1.10)) * .70
LOOP = .122; LR = .060
def loop_(p):
    x, y, z = xyz(p); a = np.arctan2(x, z - LOOP); r = np.hypot(x, z - LOOP) - LR; u, v = turn(r, y, a * .5 + .3); return u, v
def loop_half(p, s): u, v = loop_(p); return np.maximum(np.maximum(np.abs(u) - .0205, v * s - .0062), -v * s) * .75
def twist_loop_a(p): return loop_half(p, 1)
def twist_loop_b(p): return loop_half(p, -1)
def twist_gold(p):
    u, v = loop_(p); d = np.maximum(np.abs(np.abs(u) - .0225) - .0036, np.abs(v) - .0080) * .75; d = np.minimum(d, knob(p, .046, .0235, .008)); d = np.minimum(d, knob(p, -.172, .0235, .008)); x, y, z = xyz(p)
    for s in (-1, 1): d = np.minimum(d, np.hypot(np.hypot(x - s * .0125, z + .205) - .0185, y - s * .003) - .0046)
    return d
def twist_pearl(p): return pin(p, 0, 0, LOOP, .0215)
def twist_cord(p):
    x, y, z = xyz(p); d = 9.
    for k in (-1, 0, 1): d = np.minimum(d, cap(p, (0, 0, -.222), (.012 * k, .004 * k, -.262), .0036)); d = np.minimum(d, cap(p, (.012 * k, .004 * k, -.262), (.021 * k + .008, .006 * k, -.345), .0070, .0100) + .0013 * np.sin(x * 900))
    return d * .85
def twist_grip(p): return grip_(p, -.165, .042, .0185, 100)

# ---- a night written in ink (Cairo) ------------------------------------
def spline(pts, n=9):
    P = np.float32(pts); Q = np.concatenate([P[:1] * 2 - P[1:2], P, P[-1:] * 2 - P[-2:-1]]); out = []
    for k in range(1, len(Q) - 2):
        a, b, c, e = Q[k - 1:k + 3]
        for t in np.linspace(0, 1, n, endpoint=False): out.append(.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - e) * t * t + (3 * b - a - 3 * c + e) * t ** 3))
    return np.float32(out + [P[-1]])
SICKLE = spline([(0, .075, .021), (.004, .20, .023), (.012, .33, .028), (-.030, .455, .042), (-.082, .580, .056), (-.090, .715, .064), (-.040, .850, .058), (.050, .955, .040), (.140, 1.010, .003)])
def night_shape(x, z):
    d = np.full(x.shape, 9., np.float32)
    for a, b in zip(SICKLE, SICKLE[1:]): s, t = seg(x, z, a, b); d = np.minimum(d, s - a[2] - (b[2] - a[2]) * t)
    return d
def night_ink(p):
    x, y, z = xyz(p); s = night_shape(x, z); drip = 9.                                             # the ink is still wet: it runs from the hollow of the sickle
    for c, top, l, r in ((-.014, .650, .070, .0150), (.022, .800, .150, .0190), (.066, .900, .085, .0150), (.106, .948, .045, .0110)):
        t = np.clip((top - z) / l, 0, 1); neck = r * (.30 + .95 * (1 - t) ** 2.2); drip = np.minimum(drip, np.minimum(np.maximum(np.hypot(x - c, y * 1.3) - neck, np.maximum(z - top, top - l - z)) * .7, ell(p, (c, 0, top - l - r * .35), (r * .62, r * .55, r * 1.05))))
    d = np.maximum(s, np.abs(y) - np.clip(.0030 - s * .34, .003, .0135)); d = smin(d, drip, .022)
    for a, b, r in ((.168, 1.035, .0105), (.200, 1.022, .0060), (.186, 1.068, .0065), (-.150, .800, .0075), (-.168, .762, .0045)): d = np.minimum(d, pin(p, a, 0, b, r))
    return d * .85
def night_edge(p):
    """Only the outside of the sickle is ground, thin as a new moon."""
    x, y, z = xyz(p); s = night_shape(x, z); inner = night_shape(x - .017, z + .004); return np.maximum(np.maximum(np.maximum(s - .0015, -inner - .001), .47 - z), np.abs(y) - np.clip(.0042 - s * .34, .0042, .0100)) * .75
STARS = [(-.052, .520, .0060), (-.098, .600, .0080), (-.062, .660, .0055), (-.108, .735, .0065), (-.058, .790, .0095), (-.012, .850, .0060), (.012, .915, .0075), (.070, .945, .0055), (.010, .260, .0050), (.004, .370, .0065)]
def night_star(p):
    x, y, z = xyz(p); s = night_shape(x, z); d = 9.; h = np.abs(y) - np.clip(.0030 - s * .34, .003, .0135)
    for a, b, r in STARS: q = np.abs(x - a), np.abs(z - b); d = np.minimum(d, (q[0] ** .62 + q[1] ** .62) ** (1 / .62) - r * 1.75)     # four rays
    for a, b in zip(STARS[:7], STARS[1:8]): d = np.minimum(d, seg(x, z, a, b)[0] - .0011)
    return np.maximum(np.maximum(d * .5, np.abs(h) - .0022), s + .003) * .8
def night_gold(p):
    x, y, z = xyz(p); c = .118; moon = np.maximum(np.hypot(x, z - c) - .098, .098 - np.hypot(x, z - c - .044)); d = np.maximum(moon, np.abs(y) - np.clip(.004 - moon * .7, .004, .0175)) * .8             # a moon lies on its back for a guard
    d = np.minimum(d, knob(p, .046, .0235, .010)); d = np.minimum(d, knob(p, -.165, .0230, .007)); a = np.arctan2(z + .212, x); r = np.hypot(x, z + .212); return np.minimum(d, np.maximum(np.maximum(r - .030 - .012 * np.abs(np.cos(a * 4)) ** 3, .0255 - r), np.abs(y) - .0060) * .7)
def night_moon(p): return np.minimum(pin(p, 0, 0, -.212, .0200), pin(p, 0, 0, .118, .0001))
def night_grip(p): return grip_(p, -.158, .042, .0185, 100)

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
    "verdict": {"verdict_white": (verdict_white, -.01, .13, .018, .09, 1.13, .0034), "verdict_black": (verdict_black, -.18, .01, .018, .09, .97, .0034), "verdict_thread": (verdict_thread, -.015, .015, .014, .08, .91, .0024), "verdict_gold": (verdict_gold, -.145, .145, .03, -.25, .19, .0032), "verdict_day": (verdict_day, -.03, .03, .03, -.17, .07, .0028), "verdict_night": (verdict_night, -.03, .03, .03, -.17, .07, .0028)},
    "beast": {"beast_hide": (beast_hide, -.12, .15, .028, .09, 1.085, .0034), "beast_tooth": (beast_tooth, -.15, .10, .022, .10, .92, .0030), "beast_gum": (beast_gum, -.09, .10, .022, .11, .91, .0030), "beast_strap": (beast_strap, -.10, .16, .032, .23, .61, .0032), "beast_iron": (beast_iron, -.05, .15, .036, -.335, .60, .0030), "beast_lid": (beast_lid, -.19, .19, .034, .025, .16, .0032), "beast_eye": (beast_eye, -.045, .045, .030, .05, .11, .0028), "beast_slit": (beast_slit, -.012, .012, .032, .055, .105, .0018), "beast_grip": (beast_grip, -.03, .03, .03, -.18, .06, .003)},
    "palms": {"palms_edge": (palms_edge, -.08, .08, .014, .15, 1.115, .0032), "palms_glass": (palms_glass, -.07, .07, .006, .16, 1.06, .0032), "palms_drop": (palms_drop, -.05, .05, .038, .14, .97, .0028), "palms_hand": (palms_hand, -.085, .085, .068, -.012, .27, .0030), "palms_cuff": (palms_cuff, -.055, .055, .055, -.005, .065, .0030), "palms_gold": (palms_gold, -.035, .035, .035, -.175, .070, .003), "palms_tear": (palms_tear, -.03, .03, .03, -.24, -.165, .003), "palms_grip": (palms_grip, -.03, .03, .03, -.17, .025, .003)},
    "twist": {"twist_red": (twist_red, -.065, .065, .065, .18, 1.095, .0032), "twist_jade": (twist_jade, -.065, .065, .065, .18, 1.095, .0032), "twist_edge": (twist_edge, -.068, .068, .068, .17, 1.105, .0028), "twist_loop_a": (twist_loop_a, -.09, .09, .028, .03, .215, .0030), "twist_loop_b": (twist_loop_b, -.09, .09, .028, .03, .215, .0030), "twist_gold": (twist_gold, -.095, .095, .036, -.235, .22, .0030), "twist_pearl": (twist_pearl, -.025, .025, .025, .095, .15, .003), "twist_cord": (twist_cord, -.035, .050, .025, -.36, -.21, .0026), "twist_grip": (twist_grip, -.03, .03, .03, -.18, .06, .003)},
    "night": {"night_ink": (night_ink, -.18, .215, .018, .06, 1.085, .0036), "night_edge": (night_edge, -.17, .16, .014, .46, 1.03, .0032), "night_star": (night_star, -.15, .13, .020, .22, .98, .0022), "night_gold": (night_gold, -.11, .11, .030, -.26, .20, .0032), "night_moon": (night_moon, -.025, .025, .025, -.24, -.185, .003), "night_grip": (night_grip, -.03, .03, .03, -.17, .055, .003)},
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

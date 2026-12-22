"""Sculpts the drowned seaside town into godot/showcase/seatown.glb: houses that the sea has filled to the first floor, a clock tower, a tram, boardwalks, palms and boats.

Houses face +Z and stand on y = 0, which is the old street; the sea stands about 3 m above it. A name like "narrow_roof" is one part of "narrow".
Usage: python tools/sculpt/seatown.py [name ...]      (names of whole things; all of them by default. The file is only written when all are made)
"""
import sys
from village import *
from sculpt import thin
from seaside import tape, ring, rope, tilt, sx, FAR

def rnd(i): n = np.sin(i * 12.99 + 4.1) * 43758.5; return n - np.floor(n)
def tiles(u, v, row=.34, col=.30):
    """Rounded roof tiles in rows: u runs along the roof, v down its slope."""
    return .045 * np.abs(np.sin(u / col * np.pi)) + .05 * ((v / row) % 1)
def windows(p, W, D, cols, rows, w=.46, h=.42, low=.72):
    """The openings of a house: for the front and back, and for both sides. Returns [(u, v, distance outwards, opening)]."""
    x, y, z = p[..., 0], p[..., 1], p[..., 2]; out = []
    for u, d, cs in ((x, np.abs(z) - D, cols[0]), (z, np.abs(x) - W, cols[1])):
        for c in cs:
            for r in rows: out.append((u - c, y - r, d, np.maximum(arched(u - c, y - r, w, h), -low - (y - r))))
    return out
def dressing(ws, reach=.20):
    """What belongs to the openings: frames with sills and bars, panes and shutters."""
    f = g = s = None
    for u, v, d, o in ws:
        ring_ = np.maximum(np.abs(o - .07) - .075, np.abs(d) - .10); sill = np.maximum(np.maximum(np.abs(v + .80) - .07, np.abs(u) - .68), np.abs(d - .06) - .16)
        bars = np.maximum(np.maximum(np.minimum(np.abs(u) - .032, np.minimum(np.abs(v + .22), np.abs(v - .30)) - .030), o), np.abs(d + .10) - .035)
        a = np.minimum(np.minimum(ring_, sill), bars); b = np.maximum(o - .02, np.abs(d + .13) - .03); q = np.abs(u) - .80
        c = np.maximum(np.maximum(np.abs(q) - .22, np.abs(v + .06) - .66), np.abs(d - .05) - .045 + .018 * (np.abs(((v / .11) % 1) - .5) * 2) * (np.abs(q) < .17))
        f, g, s = (a, b, c) if f is None else (np.minimum(f, a), np.minimum(g, b), np.minimum(s, c))
    return f, g, s
hole = lambda ws: np.minimum.reduce([np.maximum(o, np.abs(d) - .22) for _, _, d, o in ws])
def worn(p): return noise(p * .7) * .02
def stain(f, W, D, top):                           # what the sea leaves on a wall: weed below the line, a pale band above
    return lambda p: np.maximum(np.abs(f(p)) - .016, p[..., 1] - top - .16 * noise(p * 1.3) - .10 * np.sin(p[..., 0] * 3.1 + p[..., 2] * 2.7))

# ---- a narrow house with its gable to the street ------------------------
NW, ND, NE = 2.3, 2.3, 8.3
n_win = lambda p: windows(p, NW, ND, ((-1.12, 1.12), (-1.05, 1.05)), (1.55, 4.45, 7.05))
def n_core(p): x, y = np.abs(p[..., 0]), p[..., 1]; return np.maximum(np.maximum(x - NW, np.abs(p[..., 2]) - ND), np.maximum(-y, (y - NE - (NW - x) * .85) * .76))
def narrow(p):
    d = smax(n_core(p), -hole(n_win(p)), .02); a = np.maximum(np.hypot(p[..., 0], p[..., 1] - 9.15) - .36, np.abs(np.abs(p[..., 2]) - ND) - .2); return smax(d, -a, .02) + worn(p)
def narrow_trim(p):
    x, y, z = p[..., 0], p[..., 1], p[..., 2]; f, _, _ = dressing(n_win(p)); c = n_core(p)
    f = np.minimum(f, np.maximum(np.abs(c - .05) - .08, np.minimum(np.abs(y - 2.95), np.abs(y - 5.75)) - .10)); f = np.minimum(f, np.maximum(np.abs(np.hypot(x, y - 9.15) - .40) - .07, np.abs(np.abs(z) - ND) - .10))
    q = np.maximum(np.abs(np.abs(x) - NW + .10) - .19, np.abs(np.abs(z) - ND + .10) - .19); q = np.maximum(q - .02, np.maximum(-y, y - NE)) + .025 * (np.abs(((y / .46) % 1) - .5) > .44); f = np.minimum(f, q)
    return np.minimum(f, np.maximum(np.maximum(np.abs(z - ND - .42) - .46, np.abs(x) - 1.95), np.abs(y - 5.74) - .07))
narrow_glass = lambda p: np.minimum(dressing(n_win(p))[1], np.maximum(np.hypot(p[..., 0], p[..., 1] - 9.15) - .37, np.abs(np.abs(p[..., 2]) - ND + .12) - .03))
narrow_shutter = lambda p: dressing(n_win(p))[2]
def narrow_rail(p):
    x, y, z = p[..., 0], p[..., 1], p[..., 2]; e = np.maximum(np.abs(x) - 1.90, np.abs(z - ND - .40) - .42); e = np.where(z > ND, np.abs(e), 9.)
    k = np.where(z > ND + .74, x, z); return np.minimum.reduce([np.hypot(e, y - 6.62) - .045, np.hypot(e, y - 5.90) - .030, np.maximum(np.hypot(e, (((k / .20) % 1) - .5) * .20) - .024, np.abs(y - 6.22) - .40)])
def narrow_roof(p):
    x, y, z = np.abs(p[..., 0]), p[..., 1], p[..., 2]; s = (y - NE - (NW - x) * .85) * .762; v = (NW - x) * .762 + (NE + 2 - y) * .648
    d = np.maximum(np.abs(s - .13) - .10, np.maximum(x - NW - .38, np.abs(z) - ND - .34)) - tiles(z, x * 1.31); gone = L((p - V(1.35, 9.1, -1.1)) * V(1, 1, .9)) - .75 + .3 * noise(p * 2); d = smax(d, -gone, .05); return np.minimum(d, np.hypot(np.hypot(x, y - NE - NW * .85 - .16) - .10, np.maximum(np.abs(z) - ND - .30, 0)) - .10)
# ---- a wide house with a curling gable and a band of blue tiles ---------
WW, WD_, WE = 3.2, 2.4, 6.5
w_win = lambda p: windows(p, WW, WD_, ((-2.0, 0., 2.0), (-1.1, 1.1)), (1.55, 4.55))
crest = lambda x: np.where(np.abs(x) < 1.25, 8.25 + np.sqrt(np.clip(1.25 ** 2 - x * x, 0, 9)) * .55, np.where(np.abs(x) < 2.35, 7.30 + .95 * np.clip((2.35 - np.abs(x)) / 1.1, 0, 1) ** 1.8, 7.30))
w_core = lambda p: np.maximum(np.maximum(np.abs(p[..., 0]) - WW, np.abs(p[..., 2]) - WD_), np.maximum(-p[..., 1], p[..., 1] - WE))
w_front = lambda p: np.maximum(np.maximum(np.abs(p[..., 0]) - WW, np.abs(p[..., 2] - WD_ + .16) - .20), np.maximum(5.5 - p[..., 1], (p[..., 1] - crest(p[..., 0])) * .7))
wide = lambda p: smax(np.minimum(w_core(p), w_front(p)), -np.minimum(hole(w_win(p)), np.maximum(np.hypot(p[..., 0], p[..., 1] - 7.85) - .40, np.abs(p[..., 2] - WD_) - .6)), .02) + worn(p)
def wide_trim(p):
    x, y, z = p[..., 0], p[..., 1], p[..., 2]; f, _, _ = dressing(w_win(p)); c = w_core(p); f = np.minimum(f, np.maximum(np.abs(c - .05) - .08, np.minimum(np.abs(y - 2.95), np.abs(y - 6.45)) - .11))
    f = np.minimum(f, np.maximum(np.abs((y - crest(x)) * .7) - .10, np.maximum(np.abs(z - WD_ + .16) - .30, np.abs(x) - WW - .08))); f = np.minimum(f, np.maximum(np.abs(np.hypot(x, y - 7.85) - .46) - .08, np.abs(z - WD_) - .12))
    for s in (-1, 1): f = np.minimum(f, np.minimum(np.hypot(np.hypot(x - s * 1.62, y - 7.98) - .20, z - WD_ + .02) - .07, np.minimum(L((p - V(s * 2.95, 7.62, WD_ - .16)) * V(1, .8, 1)) - .20, box(p, (s * 2.95, 7.38, WD_ - .16), (.22, .08, .22), .03))))
    q = np.maximum(np.abs(np.abs(x) - WW + .12) - .22, np.abs(np.abs(z) - WD_ + .12) - .22); return np.minimum(f, np.maximum(q, np.maximum(-y, y - 6.4)))
wide_glass = lambda p: dressing(w_win(p))[1]; wide_shutter = lambda p: dressing(w_win(p))[2]
def wide_tile(p):                                  # the frieze: plain tiles
    return np.maximum(np.abs(w_core(p) - .030) - .034, np.abs(p[..., 1] - 6.02) - .30)
def wide_ink(p):                                   # and what is painted on them
    y = p[..., 1] - 6.02; u = np.where(np.abs(p[..., 2]) - WD_ > np.abs(p[..., 0]) - WW, p[..., 0], p[..., 2]); a, b = ((u / .58) % 1 - .5) * .58, y; r = np.hypot(a, b); t = np.arctan2(b, a)
    m = np.minimum.reduce([r - .055, np.abs(r - .13 - .05 * np.cos(t * 4)) - .022, np.hypot(np.abs(a) - .29, np.abs(b) - .29) - .10, np.abs(np.abs(b) - .285) - .018]); return np.maximum(np.abs(w_core(p) - .072) - .020, np.maximum(m, np.abs(y) - .30))
def wide_roof(p):
    x, y, z = p[..., 0], p[..., 1], np.abs(p[..., 2]); s = np.maximum((y - WE - (WD_ + .1 - z) * .62) * .85, (y - WE - (WW + .1 - np.abs(x)) * .62) * .85); w = (WW - np.abs(x)) < (WD_ - z)
    return np.maximum(np.maximum(s - .16, WE - .02 - y), np.maximum(np.maximum(np.abs(x) - WW - .34, z - WD_ - .34), p[..., 2] - WD_ + .40)) - tiles(np.where(w, z, x), np.where(w, np.abs(x), z) * 1.18)
# ---- the clock tower ----------------------------------------------------
TW = 1.95
t_core = lambda p: np.maximum(np.maximum(np.abs(p[..., 0]), np.abs(p[..., 2])) - TW, np.maximum(-p[..., 1], p[..., 1] - 15.6))
def t_uv(p): a = np.abs(p[..., 2]) > np.abs(p[..., 0]); return np.where(a, p[..., 0], p[..., 2]), p[..., 1], np.maximum(np.abs(p[..., 0]), np.abs(p[..., 2])) - TW
def tower(p):
    u, y, d = t_uv(p); bell = np.maximum(np.maximum(arched(np.abs(u) - .82, y, .52, 14.0), 12.7 - y), -9.); c = smax(t_core(p), -np.maximum(bell, -d - 9), .03); slot = np.maximum(np.maximum(arched(u, y, .26, 6.7), 5.8 - y), np.abs(d) - .3)
    return smax(smax(c, -slot, .02), -np.maximum(np.maximum(np.abs(p[..., 0]), np.abs(p[..., 2])) - 1.62, np.abs(y - 13.95) - 1.25), .02) + worn(p)
def tower_trim(p):
    u, y, d = t_uv(p); s = np.maximum(np.abs(d - .06) - .13, np.minimum.reduce([np.abs(y - k) - .13 for k in (4.9, 8.7, 12.35, 15.5)])); c = np.maximum(np.maximum(np.abs(np.abs(u) - TW + .16) - .24, np.abs(d + .08) - .20), np.maximum(-y, y - 15.6)) + .03 * (np.abs(((y / .60) % 1) - .5) > .45)
    b = np.maximum(np.abs(np.maximum(arched(np.abs(u) - .82, y, .52, 14.0), 12.7 - y) - .07) - .08, np.abs(d) - .10); k = np.hypot(u, y - 10.55); r = np.maximum(np.abs(k - 1.20) - .14, np.abs(d - .04) - .14)
    f = np.minimum.reduce([np.maximum(L((np.stack([np.abs(p[..., 0]) - TW + .1, y - 16.1, np.abs(p[..., 2]) - TW + .1], -1)) * V(1, .6, 1)) - .24, -9.)]); return np.minimum.reduce([s, c, b, r, f])
tower_face = lambda p: (lambda u, y, d: np.maximum(np.hypot(u, y - 10.55) - 1.12, np.abs(d + .0) - .07))(*t_uv(p))
def tower_ink(p):                                  # the hours and the hands, stopped at ten past ten
    u, y, d = t_uv(p); v = y - 10.55; r = np.hypot(u, v); t = np.arctan2(u, v); k = ((t / (np.pi / 6) + .5) % 1 - .5) * np.pi / 6 * r; hand = lambda a, l, w: (lambda s, o: np.maximum(np.abs(o) - w * (1.1 - .6 * s / l), np.abs(s - l / 2 + .08) - l / 2 - .08))(u * np.sin(a) + v * np.cos(a), u * np.cos(a) - v * np.sin(a))
    return np.maximum(np.minimum.reduce([np.maximum(np.abs(k) - .045, np.abs(r - .90) - .11), hand(-1.02, .52, .07), hand(1.05, .80, .05), r - .09]), np.abs(d - .08) - .03)
def tower_roof(p):
    m = np.maximum(np.abs(p[..., 0]), np.abs(p[..., 2])); y = p[..., 1]; prof = np.interp(y, [15.6, 15.9, 16.8, 17.8, 18.6, 19.2], [2.30, 2.12, 1.55, .92, .36, .05]).astype(np.float32); u = np.where(np.abs(p[..., 2]) > np.abs(p[..., 0]), p[..., 0], p[..., 2]); return np.maximum((m - prof) * .8, np.maximum(15.62 - y, y - 19.2)) - tiles(u, -y, .36, .32) * .8
tower_bell = lambda p: np.minimum.reduce([smax(np.hypot(p[..., 0], p[..., 2]) - np.interp(p[..., 1], [13.1, 13.2, 13.5, 14.0, 14.25], [.70, .66, .48, .36, .10]).astype(np.float32), np.abs(p[..., 1] - 13.68) - .58, .02), L(p - V(0, 13.02, 0)) - .13, cap(p, (0, 14.2, 0), (0, 14.9, 0), .06, .06), L(p - V(0, 19.35, 0)) - .20, cap(p, (0, 19.2, 0), (0, 20.5, 0), .05, .02), cap(p, (-.35, 20.0, 0), (.35, 20.0, 0), .035, .035)])
# ---- a tram, nose towards +X --------------------------------------------
def t_plan(p, r=.0): return np.hypot(np.maximum(np.abs(p[..., 0]) - 2.7, 0) * .95, np.maximum(np.abs(p[..., 2]) - .35, 0) * 1.0) - .78 - r
def tram_win(p): x, y, z = p[..., 0], p[..., 1], p[..., 2]; a = np.maximum(np.maximum(np.abs(((x / 1.02 + .5) % 1 - .5) * 1.02) - .39, np.abs(x) - 2.62), np.where(np.abs(z) > .6, -1., 9.)); b = np.maximum(np.abs(((z / .72 + .5) % 1 - .5) * .72) - .28, np.where(np.abs(x) > 2.8, np.abs(z) - 1.0, 9.)); return np.maximum(np.minimum(a, b), np.abs(y - 2.02) - .44)
tram = lambda p: smax(t_plan(p, .02), np.abs(p[..., 1] - .92) - .52, .05); tram_top = lambda p: smax(smax(t_plan(p), np.abs(p[..., 1] - 2.02) - .62, .02), -np.maximum(tram_win(p), -t_plan(p) - .16), .02)
tram_glass = lambda p: np.maximum(np.abs(t_plan(p) + .07) - .02, tram_win(p) - .02); tram_roof = lambda p: np.minimum(smax(smax(t_plan(p, .10), p[..., 1] - 2.86 + .10 * p[..., 2] ** 2, .06), 2.58 - p[..., 1], .02), box(p, (0, 2.90, 0), (1.9, .16, .42), .08))
def tram_trim(p):
    q = V(1, 1, 1) * p; x, y, z = np.abs(p[..., 0]), p[..., 1], np.abs(p[..., 2]); d = np.minimum.reduce([np.maximum(np.abs(t_plan(p, .03)) - .035, np.minimum(np.abs(y - 1.42), np.abs(y - .44)) - .045), np.maximum(t_plan(p, -.06), np.abs(y - .34) - .14), box(np.stack([x, y, z], -1), (3.52, .34, 0), (.16, .10, .75), .05)])
    for a in (-1.6, 1.6): d = np.minimum(d, np.maximum(np.hypot(np.abs(p[..., 0] - a) - .45, y - .22) - .30, np.abs(z - .62) - .07))
    return np.minimum.reduce([d, cap(p, (-.3, 3.0, 0), (-2.9, 4.5, 0), .040, .030), np.hypot(np.hypot(p[..., 0] + 2.95, y - 4.55) - .08, p[..., 2]) - .03])
tram_band = lambda p: np.maximum(np.abs(t_plan(p, .02)) - .022, np.abs(p[..., 1] - 1.16) - .07); tram_lamp = lambda p: np.minimum(ell(np.stack([np.abs(p[..., 0]), p[..., 1], p[..., 2]], -1), (3.50, .98, 0), (.09, .17, .17)), box(np.stack([np.abs(p[..., 0]), p[..., 1], p[..., 2]], -1), (3.36, 2.70, 0), (.14, .14, .42), .03))
# ---- things on the water and the sand -----------------------------------
def deck(p):                                       # 3 m of boardwalk along Z, its planks at y = 0
    x, y, z = p[..., 0], p[..., 1], p[..., 2]; i = np.floor(z / .30); f = (z / .30 - i - .5) * .30; e = 1.62 + .16 * (rnd(i + 7) - .5); d = np.maximum(np.maximum(np.abs(f) - .132, np.abs(x + .10 * (rnd(i) - .5)) - e), np.abs(y + .045 + .02 * rnd(i * 3 + 1)) - .045) - .008; return np.maximum(d, np.abs(z) - 1.5) + .006 * np.sin(x * 22 + i * 3) * np.sin(z * 60)
def deck_post(p):
    q = np.stack([np.abs(p[..., 0]), p[..., 1], p[..., 2]], -1); d = np.maximum(np.maximum(np.abs(q[..., 0] - 1.15) - .08, np.abs(p[..., 1] + .20) - .10), np.abs(p[..., 2]) - 1.5); return np.minimum(d, np.minimum(cap(q, (1.48, -3.0, 0), (1.50, .10, 0), .13, .12), cap(p, (-1.5, -.24, 0), (1.5, -.24, 0), .08, .08))) + .010 * np.sin(np.arctan2(q[..., 0] - 1.49, p[..., 2]) * 7)
def ropes(p): q = np.stack([np.abs(p[..., 0]), p[..., 1], p[..., 2]], -1); s = q[..., 2]; return np.minimum(np.maximum(np.hypot(q[..., 0] - 1.56, q[..., 1] - .52 - .16 * s * s) - .026, np.abs(s) - 1.5), np.hypot(np.hypot(q[..., 0] - 1.56, np.abs(s) - 1.5) - .085, q[..., 1] - .87) - .026)
def rope_post(p): q = np.stack([np.abs(p[..., 0]), p[..., 1], p[..., 2]], -1); return np.minimum(cap(q, (1.56, -.3, 1.5), (1.56, .98, 1.5), .085, .075), L((q - V(1.56, 1.02, 1.5)) * V(1, 1.4, 1)) - .10)
def hull(p, r=0.): x, y, z = p[..., 0], p[..., 1], p[..., 2]; k = np.clip(1 - (np.abs(z) / 1.75) ** 2.4, 0, 1); return (np.hypot(x / np.maximum(.72 * k, .02), np.minimum(y - .58 - .16 * (z / 1.7) ** 2, 0) / .56) - 1) * .45 * np.maximum(k, .25) - r
boat = lambda p: smax(smax(hull(p), -(hull(p) + .05), .01), np.maximum(p[..., 1] - .60 - .16 * (p[..., 2] / 1.7) ** 2, np.abs(p[..., 2]) - 1.70), .01); boat_rim = lambda p: np.minimum(np.maximum(np.abs(hull(p) + .02) - .055, np.maximum(np.abs(p[..., 1] - .60 - .16 * (p[..., 2] / 1.7) ** 2) - .045, np.abs(p[..., 2]) - 1.68)), np.minimum.reduce([np.maximum(np.maximum(np.abs(p[..., 2] - c) - .13, np.abs(p[..., 1] - .42) - .025), hull(p)) for c in (-.8, .15, .95)]))
oars = lambda p: np.minimum.reduce([np.minimum(cap(p, (s * .25, .62, -1.3), (s * .55, .72, 1.0), .028, .028), ell(tilt(p, (s * .60, .74, 1.25), 0, 0), (0, 0, 0), (.10, .03, .32))) for s in (-1, 1)])
def hut(p): return np.maximum(np.maximum(np.abs(p[..., 0]) - .85, np.abs(p[..., 2]) - .80), np.maximum(.18 - p[..., 1], (p[..., 1] - 2.0 - (.85 - np.abs(p[..., 0])) * .9) * .74)) + .010 * (np.abs(((p[..., 0] / .17) % 1) - .5) > .44)
hut_band = lambda p: np.maximum(np.abs(hut(p)) - .014, np.minimum(np.where(np.abs(p[..., 2]) > .79, (np.abs(((p[..., 0] / .68 + .25) % 1) - .5) - .25) * .68, 9.), np.where(np.abs(p[..., 0]) > .84, (np.abs(((p[..., 2] / .68 + .25) % 1) - .5) - .25) * .68, 9.)))
def hut_trim(p): x = np.abs(p[..., 0]); d = np.maximum(np.abs((p[..., 1] - 2.12 - (.85 - x) * .9) * .74) - .05, np.maximum(x - 1.05, np.abs(p[..., 2]) - .98)); q = np.stack([x, p[..., 1], np.abs(p[..., 2])], -1); d = np.minimum(d, box(q, (.6, .05, .6), (.09, .22, .09), .02)); o = np.maximum(arched(p[..., 0], p[..., 1], .36, 1.35), .2 - p[..., 1]); return np.minimum(d, np.minimum(np.maximum(np.abs(o - .04) - .05, np.abs(p[..., 2] - .82) - .05), box(p, (0, .12, 0), (.95, .05, .92), .02)))
hut_door = lambda p: np.maximum(np.maximum(arched(p[..., 0], p[..., 1], .36, 1.35), .2 - p[..., 1]), np.abs(p[..., 2] - .81) - .03) + .008 * (np.abs(((p[..., 0] / .12) % 1) - .5) > .42)
def sector(p, n): return ((np.arctan2(p[..., 0], p[..., 2]) / (2 * np.pi / n)) % 1 - .5)
sun_ = lambda p: (lambda r, a: np.maximum(np.abs((p[..., 1] - 2.25 + .34 * r + .10 * r * r - .05 * np.abs(np.cos(a * 4)) * r) * .9) - .022, r - 1.42 - .05 * np.abs(np.sin(a * 4))))(np.hypot(p[..., 0], p[..., 2]), np.arctan2(p[..., 0], p[..., 2]))
parasol = sun_; parasol_band = lambda p: np.maximum(np.abs(sun_(p)) - .022, (np.abs(sector(p, 4)) - .25) * np.hypot(p[..., 0], p[..., 2]) * 1.5); parasol_pole = lambda p: np.minimum(cap(p, (0, -.3, 0), (0, 2.34, 0), .035, .03), L(p - V(0, 2.38, 0)) - .06)
buoy = lambda p: np.minimum.reduce([ell(p, (0, .10, 0), (.52, .34, .52)), smax(np.hypot(p[..., 0], p[..., 2]) - .34 + .16 * p[..., 1], np.abs(p[..., 1] - .75) - .55, .03)]); buoy_band = lambda p: np.maximum(np.abs(buoy(p)) - .016, np.abs(p[..., 1] - .86) - .16); buoy_lamp = lambda p: L(p - V(0, 1.48, 0)) - .13; buoy_top = lambda p: np.minimum(ring(p, 1.34, .16, .03), np.minimum.reduce([cap(p, (.17 * np.cos(a), 1.2, .17 * np.sin(a)), (.05 * np.cos(a), 1.74, .05 * np.sin(a)), .018, .018) for a in np.arange(4) * np.pi / 2]))
lamp = lambda p: np.minimum.reduce([cap(p, (0, 0, 0), (0, 3.9, 0), .085, .055), cap(p, (0, 0, 0), (0, .5, 0), .17, .12), ring(p, 1.1, .07, .035), rope(p, [(0, 3.8, 0), (0, 4.35, .12), (0, 4.50, .50), (0, 4.28, .78)], [.045, .042, .038, .034], .01, 5), np.hypot(np.hypot(p[..., 1] - 3.98, p[..., 2] - .24) - .16, p[..., 0]) - .025, smax(np.hypot(p[..., 0], p[..., 2] - .78) - .05 - .85 * np.clip(4.30 - p[..., 1], 0, .26), np.abs(p[..., 1] - 4.17) - .13, .01)]); lamp_glow = lambda p: ell(p, (0, 3.96, .78), (.17, .19, .17))
# palms: a leaning trunk and fronds that split into fingers
TR = [(0, -.4, 0), (.10, 1.2, .0), (.42, 2.7, .05), (.95, 4.1, .10), (1.35, 5.0, .12)]
palm = lambda p: rope(p, TR, [.27, .19, .16, .145, .15], .03, 6) + .022 * np.abs(((p[..., 1] / .26) % 1) - .5)
nuts = lambda p: np.minimum.reduce([L(p - V(1.35 + .20 * np.cos(a), 4.90 - .05 * (i % 2), .12 + .20 * np.sin(a))) - .135 for i, a in enumerate(np.arange(5) * 1.256)])
def fronds(p):
    d = FAR(p)
    for i in range(10):
        a = i * 2 * np.pi / 10 + .2 * (i % 3); l = 2.35 + .35 * (i % 3); up = .55 + .35 * (i % 2); c, s = np.cos(a), np.sin(a); q = p - V(1.35, 5.05, .12); r, t = q[..., 0] * c + q[..., 2] * s, -q[..., 0] * s + q[..., 2] * c; k = np.clip(r / l, 0, 1); y = q[..., 1] - (up * np.sin(k * 2.2) * 1.0 - 1.75 * k ** 2.4)
        w = .50 * np.sin(np.pi * np.clip(k * .93 + .07, 0, 1)) ** .6; teeth = np.abs(((r - .75 * np.abs(t)) / .19) % 1 - .5) * .19 - .072; leaf = np.maximum.reduce([np.abs(y + .55 * np.abs(t)) * .8 - .020, np.abs(t) - w, np.where(np.abs(t) > .05, teeth, -1.) * .9, -r, r - l]); rib = np.maximum(np.hypot(y, t) - .035 * (1.2 - k), np.maximum(-r, r - l)); d = np.minimum(d, np.minimum(leaf, rib))
    return d * .8
def rock(p): return np.maximum(blobs(p, [(-.5, .1, 0, .75), (.5, .05, .2, .65), (.1, .45, -.2, .62), (-.1, .0, .6, .5)], .15) + noise(p * 1.4) * .10 + .05 * np.abs(np.sin(p[..., 0] * 4) * np.sin(p[..., 1] * 5)), -p[..., 1] - .6)
def shells(p): q = p; a = np.arctan2(q[..., 0], q[..., 2] + .16); r = np.hypot(q[..., 0], q[..., 2] + .16); return np.maximum(np.abs(q[..., 1] - .10 * np.sin(np.clip(r / .34, 0, 1) * np.pi)) - .022 + .010 * np.cos(a * 11), np.maximum(r - .34 - .012 * np.cos(a * 11), np.abs(a) - 1.15)) * .8
def star(p): a = np.arctan2(p[..., 0], p[..., 2]); r = np.hypot(p[..., 0], p[..., 2]); return smax(r - .16 - .11 * np.cos(a * 5), np.abs(p[..., 1]) - .055 * np.clip(1.2 - r * 3, .2, 1), .02) * .8
def anchor(p): return np.minimum.reduce([cap(p, (0, .3, 0), (0, 2.3, 0), .10, .09), cap(p, (-.55, 1.95, 0), (.55, 1.95, 0), .07, .07), np.hypot(np.hypot(p[..., 0], p[..., 1] - 2.50) - .18, p[..., 2]) - .05, np.maximum(np.hypot(np.hypot(p[..., 0], p[..., 1] - 1.15) - .95, p[..., 2]) - .10, p[..., 1] - .75), np.minimum.reduce([smax(np.abs(p[..., 2]) - .07, np.maximum(np.abs(s * p[..., 0] - .88) + .7 * np.abs(p[..., 1] - .92) - .26, .55 - p[..., 1]), .02) for s in (-1, 1)])])
# what the soldiers left: a post driven into the sea bed, and a link of its chain
pylon = lambda p: np.minimum.reduce([smax(np.maximum(np.abs(p[..., 0]), np.abs(p[..., 2])) - .55 + .035 * p[..., 1], np.abs(p[..., 1] - 3.0) - 4.6, .05)] + [box(p, (0, y, 0), (.66 - .035 * y, .13, .66 - .035 * y), .03) for y in (.4, 2.6, 4.8, 7.4)] + [np.hypot(np.hypot(p[..., 1] - 6.4, p[..., 2] - .62) - .42, p[..., 0]) - .11])
pylon_flag = lambda p: np.maximum(np.maximum(np.abs(p[..., 0]) - .42, np.maximum(p[..., 1] - 5.6, 3.1 + .45 * np.abs(p[..., 0]) / .42 - p[..., 1])), np.abs(p[..., 2] - .50 - .03 * np.sin(p[..., 1] * 5)) - .02); pylon_ink = lambda p: np.maximum(np.minimum.reduce([np.maximum(np.abs(p[..., 0]) + .8 * np.abs(p[..., 1] - 4.6) - .26, -(np.abs(p[..., 0]) + .8 * np.abs(p[..., 1] - 4.6) - .15)), np.maximum(np.abs(p[..., 0]) - .30, np.abs(p[..., 1] - 3.95) - .05)]), np.abs(p[..., 2] - .52 - .03 * np.sin(p[..., 1] * 5)) - .02)
link = lambda p: np.hypot(np.maximum(np.abs(np.hypot(p[..., 0], np.maximum(np.abs(p[..., 2]) - .20, 0)) - .26), 0), p[..., 1]) - .085

THINGS = {
    "narrow": (((-2.8, -.05, -2.8), (2.8, 10.8, 3.4)), .046, {"": narrow, "_trim": narrow_trim, "_glass": narrow_glass, "_shutter": narrow_shutter, "_rail": narrow_rail, "_roof": narrow_roof, "_stain": stain(narrow, NW, ND, 3.65)}),
    "wide": (((-3.7, -.05, -2.9), (3.7, 9.4, 2.9)), .046, {"": wide, "_trim": wide_trim, "_glass": wide_glass, "_shutter": wide_shutter, "_tile": wide_tile, "_ink": wide_ink, "_roof": wide_roof, "_stain": stain(wide, WW, WD_, 3.65)}),
    "tower": (((-2.5, -.05, -2.5), (2.5, 20.7, 2.5)), .055, {"": tower, "_trim": tower_trim, "_face": tower_face, "_ink": tower_ink, "_roof": tower_roof, "_bell": tower_bell, "_stain": stain(tower, TW, TW, 3.8)}),
    "tram": (((-3.9, -.15, -1.4), (3.9, 4.8, 1.4)), .030, {"": tram, "_top": tram_top, "_glass": tram_glass, "_roof": tram_roof, "_trim": tram_trim, "_band": tram_band, "_lamp": tram_lamp}),
    "deck": (((-1.9, -3.1, -1.6), (1.9, .2, 1.6)), .026, {"": deck, "_post": deck_post}), "ropes": (((-1.75, -.4, -1.7), (1.75, 1.2, 1.7)), .022, {"": ropes, "_post": rope_post}),
    "boat": (((-.9, -.1, -1.9), (.9, 1.0, 1.9)), .020, {"": boat, "_rim": boat_rim, "_oars": oars}), "hut": (((-1.2, -.2, -1.1), (1.2, 3.1, 1.1)), .024, {"": hut, "_band": hut_band, "_trim": hut_trim, "_door": hut_door}),
    "parasol": (((-1.6, -.4, -1.6), (1.6, 2.6, 1.6)), .024, {"": parasol, "_band": parasol_band, "_pole": parasol_pole}), "buoy": (((-.6, -.3, -.6), (.6, 1.9, .6)), .018, {"": buoy, "_band": buoy_band, "_lamp": buoy_lamp, "_top": buoy_top}), "lamp": (((-.35, -.1, -.3), (.35, 4.7, 1.1)), .020, {"": lamp, "_glow": lamp_glow}),
    "palm": (((-1.9, -.5, -3.0), (4.5, 6.2, 3.2)), .034, {"": palm, "_nuts": nuts, "_leaf": fronds}), "rock": (((-1.5, -.7, -1.3), (1.5, 1.4, 1.4)), .035, {"": rock}), "shell": (((-.4, -.05, -.25), (.4, .2, .25)), .010, {"": shells}), "star": (((-.3, -.1, -.3), (.3, .1, .3)), .010, {"": star}),
    "anchor": (((-1.3, .0, -.2), (1.3, 2.9, .2)), .024, {"": anchor}), "pylon": (((-.8, -1.8, -.8), (.8, 7.8, 1.2)), .036, {"": pylon, "_flag": pylon_flag, "_ink": pylon_ink}), "link": (((-.4, -.12, -.6), (.4, .12, .6)), .020, {"": link})}
def make_one(job):
    name, part = job; (lo, hi), h, fs = THINGS[name]
    if part in ("_ink", "_tile", "_rail", "_glass", "_band", "_stain"): h = min(h, .036)
    return name + part, thin(fs[part], mesh(fs[part], lo, hi, h), .40)
if __name__ == "__main__":
    import multiprocessing as mp, time
    only = sys.argv[1:]; jobs = [(n, k) for n in THINGS if not only or n in only for k in THINGS[n][2]]; t = time.time()
    with mp.get_context("fork").Pool(3) as pool: made = dict(pool.imap_unordered(make_one, jobs, 1))
    print(round(time.time() - t), "s"); write_scenery(OUT / ("seatown.glb" if not only else "seatown_part.glb"), {n + k: made[n + k] for n, k in jobs})

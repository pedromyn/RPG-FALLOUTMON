"""Sculpts what surrounds the first village into godot/showcase/village_more.glb: a watermill, a forge, a greenhouse of church glass,
dens for monsters, beehives, a great tree with a house in it, and the tram station behind the spring.
Everything stands on y = 0 and faces +Z. A name like "forge_roof" is one part of "forge".
Usage: python tools/sculpt/village_more.py [name ...]      (with names it only writes those, to village_part.glb)
"""
from village import *
from seaside import rope, tilt, ring

mir = lambda p: np.stack([np.abs(p[..., 0]), p[..., 1], np.abs(p[..., 2])], -1)
polar = lambda p: (np.hypot(p[..., 0], p[..., 2]), np.arctan2(p[..., 0], p[..., 2]))
planks = lambda u, w=.2, t=.012: t * np.clip((np.abs(u / w % 1 - .5) - .44) / .05, 0, 1)
def rnd(i): n = np.sin(i * 12.99 + 4.1) * 43758.5; return n - np.floor(n)
def scales(u, v, row=.34, col=.32): f = v / row % 1; return .045 + .05 * f + .02 * np.abs(np.sin(u / col * np.pi))

# ---- the watermill ------------------------------------------------------
MILL = House(2.3, 1.9, 3.9, 1.05, -.8, [(.9, 1.45, .42, .42), (-.9, 3.05, .36, .36), (.9, 3.05, .36, .36)], lean=.02, seed=7)
def wheel(p):                                      # turns round X, its middle at the origin
    r, a = np.hypot(p[..., 1], p[..., 2]), np.arctan2(p[..., 1], p[..., 2]); x = np.abs(p[..., 0]); d = np.maximum(np.abs(r - 1.72) - .10, np.abs(x - .42) - .05); k = ((a / (np.pi / 6)) % 1 - .5) * np.pi / 6 * r
    d = np.minimum(d, np.maximum(np.maximum(np.abs(k) - .055, np.abs(x - .42) - .04), r - 1.7)); k2 = ((a / (np.pi / 8)) % 1 - .5) * np.pi / 8 * r
    d = np.minimum(d, np.maximum(np.maximum(np.abs(k2) - .035, x - .52), np.abs(r - 1.80) - .24)); return np.minimum(d, np.maximum(r - .17, x - .75)) + .006 * np.sin(p[..., 0] * 40)
def trough(p):                                     # 3 m of a channel on legs, along Z
    x, y, z = p[..., 0], p[..., 1], p[..., 2]; d = np.maximum(np.maximum(np.abs(x) - .40, np.abs(y - 3.75) - .22), -np.maximum(np.abs(x) - .32, 3.63 - y)); d = np.maximum(d, np.abs(z) - 1.5) + planks(z, .75)
    q = mir(p); return np.minimum.reduce([d, bar(q, (.62, 0, 1.0), (.30, 3.55, 1.0), (.075, .075)), box(q, (0, 3.45, 1.0), (.50, .07, .08), .02), np.maximum(bar(p, (-.5, 1.0, 1.0), (.42, 2.6, 1.0), (.05, .04)), -9 + 0 * x), bar(p, (.5, 1.0, -1.0), (-.42, 2.6, -1.0), (.05, .04))])
trough_water = lambda p: box(p, (0, 3.80, 0), (.33, .03, 1.5), .01)
def sacks(p): return np.minimum.reduce([smax(ell(p, c, (.30, .40 * k, .26)), -p[..., 1], .04) for c, k in (((-.35, .30, 0), 1.), ((.30, .28, .05), .95), ((0, .26, .42), .9))] + [ell(p, c, (.09, .12, .08)) for c in ((-.35, .72, 0), (.30, .68, .05), (0, .64, .42))]) + noise(p * 4) * .02
# ---- the forge ----------------------------------------------------------
f_slope = lambda p: 3.55 - .34 * (p[..., 2] + 1.9) * .62 + .05 * np.sin(p[..., 0] * 1.2)
def forge(p): q = mir(p); return np.minimum.reduce([bar(q, (2.45, 0, 1.75), (2.45, 3.0, 1.75), (.12, .12)), box(p, (0, 2.62, 1.75), (2.7, .11, .10), .02), box(p, (0, 3.42, -1.75), (2.7, .11, .10), .02)] + [bar(q, (2.45, 2.0, 1.75), (1.85, 2.6, 1.75), (.07, .06))] + [np.maximum(np.abs(p[..., 2] + 1.85) - .05, np.maximum(np.abs(p[..., 0]) - 2.45, np.abs(p[..., 1] - 1.7) - 1.7)) + planks(p[..., 0], .28, .02), box(p, (1.75, .82, .95), (.62, .06, .36), .02), bar(np.abs(p - V(1.75, 0, .95)) , (.5, 0, .26), (.5, .8, .26), (.05, .05))])
forge_roof = lambda p: np.maximum(np.abs(p[..., 1] - f_slope(p) - .10) * .9 - scales(p[..., 0], p[..., 2]), np.maximum(np.abs(p[..., 0]) - 2.95, np.abs(p[..., 2] + .05) - 2.35)) * .8
def hearth(p):
    x, y, z = p[..., 0], p[..., 1], p[..., 2]; q = p - V(-1.35, 0, -1.0); d = box(q, (0, .5, 0), (.85, .5, .72), .04); d = np.maximum(d, -np.maximum(np.maximum(np.abs(q[..., 0]) - .58, .82 - y), np.abs(q[..., 2] - .12) - .48)); hood = np.maximum(np.maximum(np.abs(q[..., 0]), np.abs(q[..., 2] + .1) * 1.15) - np.interp(y, [1.7, 2.5, 2.7, 6.2], [.88, .46, .40, .36]).astype(np.float32), np.abs(y - 3.95) - 2.25)
    d = np.minimum(d, np.maximum(hood, -np.maximum(np.maximum(np.abs(q[..., 0]), np.abs(q[..., 2] + .1)) - .24, 5.8 - y))); d = np.minimum(d, box(np.stack([np.abs(q[..., 0]), y, q[..., 2]], -1), (.72, 1.35, -.45), (.12, .45, .18), .03)); return np.minimum(d, box(q, (0, 6.2, -.1), (.46, .09, .46), .03)) + courses(p, .24, .46) * .8 + noise(p * 2) * .015
coals = lambda p: blobs(p, [(-1.35 + a, .86, -.88 + b, .16) for a, b in ((-.35, 0), (-.1, .15), (.15, -.1), (.38, .1), (0, -.2))], .05) + lumps(p, .05, 14.)
def iron_(p):                                      # anvil on its block, tongs and blades on the wall
    q = p - V(.25, 0, .35); d = np.minimum.reduce([box(q, (0, .93, 0), (.34, .09, .13), .02), smax(ell(q, (.44, .95, 0), (.28, .07, .09)), q[..., 1] - 1.02, .01), box(q, (0, .78, 0), (.13, .10, .09), .03), box(q, (0, .67, 0), (.22, .05, .14), .02)])
    for i, (a, l) in enumerate(((.35, .9), (.75, 1.15), (1.15, .8), (1.55, 1.0), (1.95, .7))): d = np.minimum(d, np.maximum(np.maximum(np.abs(p[..., 0] - a) - .055 * np.clip((2.35 - p[..., 1]) * 0 + (p[..., 1] - 2.35 + l) / .22, 0, 1), np.abs(p[..., 2] + 1.74) - .025), np.abs(p[..., 1] - 2.35 + l / 2) - l / 2)); d = np.minimum(d, box(p, (a, 2.36, -1.74), (.14, .035, .04), .01))
    return d
block_ = lambda p: np.minimum(np.maximum(np.hypot(p[..., 0] - .25, p[..., 2] - .35) - .27, np.abs(p[..., 1] - .31) - .31) + .012 * np.sin(np.arctan2(p[..., 0] - .25, p[..., 2] - .35) * 11), box(p, (1.15, 2.05, -1.80), (1.1, .05, .04), .01))
# ---- a greenhouse made of the hall's old windows --------------------------
GW, GD, GH, GP = 2.1, 3.4, 2.1, .95
g_ = lambda p: np.maximum(np.maximum(np.abs(p[..., 0]) - GW, np.abs(p[..., 2]) - GD), np.maximum(-p[..., 1], (p[..., 1] - GH - (GW - np.abs(p[..., 0])) * GP) * .72))
def g_uv(p): x, y, z = np.abs(p[..., 0]), p[..., 1], np.abs(p[..., 2]); end = z - GD > np.maximum(x - GW, (y - GH - (GW - x) * GP) * .72); top = (y - GH - (GW - x) * GP) * .72 > x - GW; return np.where(end, p[..., 0], p[..., 2]), np.where(end, y, np.where(top, GH + (GW - x) * 1.38, y)), end
g_door = lambda p: np.maximum(pointed(p[..., 0], p[..., 1], .62, 1.35, 1.35), .5 - p[..., 2])
def g_cell(p): u, v, e = g_uv(p); r = np.floor(v / .72); i = np.floor(u / .68 + .5 * (r % 2)); f = (u / .68 + .5 * (r % 2)) % 1 - .5; g = v / .72 % 1 - .5; dia = np.abs(f) * .68 + np.abs(g) * .72; return np.minimum(np.minimum(np.abs(np.abs(f) - .5) * .68, np.abs(np.abs(g) - .5) * .72), np.abs(dia - .30) * .7), (rnd(i * 3.1 + r * 7.7 + e * 5 + (dia < .30) * 17) * 4).astype(int), v
def glass_pane(k): return lambda p: np.maximum(np.maximum(np.abs(g_(p) + .04) - .022, np.maximum(.035 - g_cell(p)[0], .62 - p[..., 1])), np.maximum(np.where(g_cell(p)[1] == k, -1., .05), -g_door(p)))
def green_lead(p): x, y = np.abs(p[..., 0]), p[..., 1]; d = np.maximum(np.maximum(np.abs(g_(p) + .04) - .04, g_cell(p)[0] - .032), .6 - y); q = mir(p); edge = np.minimum.reduce([np.maximum(np.maximum(np.abs(x - GW) - .08, np.abs(q[..., 2] - GD) - .08), y - GH), np.hypot(x - GW, y - GH) - .08 + 9 * (q[..., 2] > GD + .1), np.hypot(x, y - GH - GW * GP) - .10 + 9 * (q[..., 2] > GD + .15), np.maximum(np.abs((y - GH - (GW - x) * GP) * .72) - .07, np.maximum(np.abs(q[..., 2] - GD) - .08, x - GW - .08))]); return np.maximum(np.minimum(np.minimum(d, edge), np.maximum(np.abs(g_door(p) - .04) - .07, np.abs(p[..., 2] - GD) - .11)), np.minimum(g_door(p) * -1 + .0, 9.)) if True else d
green_base = lambda p: np.maximum(np.maximum(np.abs(g_(p)) - .12, np.abs(p[..., 1] - .30) - .32), -g_door(p)) + courses(p, .22, .42) * .7
# ---- a den: a small hill with a round door ----------------------------------
hill = lambda p: smax(ell(p, (0, 0, -.35), (1.75, 1.75, 1.75)) + noise(p * 1.2) * .10, -p[..., 1], .03); den = lambda p: smax(hill(p), -np.maximum(np.hypot(p[..., 0], p[..., 1] - .62) - .62, .3 - p[..., 2]), .05)
den_ring = lambda p: (lambda r, a: np.maximum(np.abs(r - .70) - .13, np.abs(p[..., 2] - 1.12) - .22) + .02 * (np.abs((a / .42) % 1 - .5) > .43))(np.hypot(p[..., 0], p[..., 1] - .62), np.arctan2(p[..., 0], p[..., 1] - .62)); den_door = lambda p: np.maximum(np.hypot(p[..., 0], p[..., 1] - .62) - .60, np.abs(p[..., 2] - 1.02) - .05) + planks(p[..., 0], .19, .015)
den_dark = lambda p: np.minimum(np.maximum(np.hypot(p[..., 0], p[..., 1] - .52) - .30, np.abs(p[..., 2] - 1.085) - .012), np.maximum(np.abs(np.hypot(p[..., 0], p[..., 1] - .52) - .33) - .03, np.abs(p[..., 2] - 1.09) - .02) + 9)
den_flue = lambda p: np.minimum(cap(p, (.55, 1.2, -.6), (.60, 2.15, -.62), .13, .12), ring(p - V(.60, 2.15, -.62), 0, .12, .045)); den_bloom = lambda p: np.minimum.reduce([L(p - c) - .055 for c in [V(1.73 * np.sin(a) * np.cos(e), 1.75 * np.sin(e) + .02, 1.73 * np.cos(a) * np.cos(e) - .35) for a, e in ((-.9, .5), (-.7, .85), (.8, .7), (1.2, .4), (2.0, .8), (-1.6, .6), (.2, 1.2), (-2.4, .5), (2.9, .7), (-.3, 1.0))]])
# ---- hives on a bench ---------------------------------------------------------
def hives(p):
    d = far(p)
    for x, s in ((-.95, 1.), (0, 1.12), (.95, .94)): q = (p - V(x, .52, 0)) / s; r = np.hypot(q[..., 0], q[..., 2]); d = np.minimum(d, np.maximum(np.maximum(r - .36 * np.sqrt(np.clip(1 - np.clip(q[..., 1] / .74, 0, 1) ** 2.4, 0, 1)) - .028 * np.abs(np.sin(q[..., 1] / .11 * np.pi)), np.maximum(-q[..., 1], q[..., 1] - .77)), -np.maximum(np.hypot(q[..., 0], q[..., 1] - .13) - .075, -q[..., 2])) * s)
    return d * .85
hive_wood = lambda p: np.minimum(box(p, (0, .47, 0), (1.5, .05, .45), .02), bar(mir(p), (1.25, 0, .32), (1.25, .45, .32), (.06, .06)))
# ---- the great tree and the house in it --------------------------------------
TH = 5.6
trunk_ = lambda p: (lambda r, a: (r - np.interp(p[..., 1], [0, .5, 1.4, 4, 7, 10], [2.1, 1.55, 1.22, 1.05, .92, .55]).astype(np.float32) - .12 * np.sin(a * 5 + p[..., 1] * .5) - np.clip(1.1 - p[..., 1], 0, 1.2) * .40 * np.maximum(0, np.cos(a * 5 + .4))) * .75)(*polar(p))
BR = [((0, 7, 0), (2.6, 9.2, .6), (4.4, 10.6, 1.2)), ((0, 6.8, 0), (-2.5, 9.0, 1.4), (-4.4, 10.8, 1.8)), ((0, 7.4, 0), (.4, 9.6, -2.6), (.8, 11.4, -4.3)), ((0, 8.4, 0), (-.8, 10.6, -.4), (-1.2, 13, -.6)), ((0, 4.2, 0), (-2.4, 5.6, -1.6), (-4.0, 7.4, -2.6))]
def tree(p):
    d = np.maximum(trunk_(p), np.maximum(-p[..., 1] - .3, p[..., 1] - 10))
    for b in BR: d = smin(d, rope(p, b, [.72, .48, .24], .05, 4), .35)
    return d + .05 * np.abs(np.sin(np.arctan2(p[..., 0], p[..., 2]) * 9 + p[..., 1] * .7)) + noise(p * 1.4) * .04
CR = [(4.3, 11.0, 1.2, 2.5), (-4.4, 11.2, 1.8, 2.6), (.8, 11.8, -4.2, 2.7), (-1.2, 13.6, -.6, 3.0), (1.9, 13.0, -1.2, 2.5), (-3.2, 12.2, -2.2, 2.3), (1.4, 12.2, 2.2, 2.2), (-1.8, 12.4, 2.4, 2.1), (4.0, 11.4, -2.2, 2.0), (-4.1, 7.9, -2.7, 1.5)]
crown = lambda p: np.maximum(blobs(p, CR, .5) + lumps(p, .30, 2.3) + noise(p * 1.1) * .18, -99.)
ty = lambda p: p - V(0, TH, 0)
def t_deck(p): r, a = polar(p); return np.maximum(np.maximum(r - 4.1, .95 - r), np.abs(p[..., 1] - TH + .10) - .09) + planks(p[..., 0], .34, .03)
def t_frame(p):                                    # rail, struts and a stair that winds round the trunk
    r, a = polar(p); y = p[..., 1] - TH; gap = np.where(np.abs(a - 2.55) < .24, 9., 0.); k = ((a / (np.pi / 12)) % 1 - .5) * np.pi / 12 * r; d = np.minimum(np.hypot(r - 3.95, np.minimum(np.abs(y - .95), np.abs(y - .50))) - .05, np.maximum(np.hypot(k, r - 3.95) - .06, np.abs(y - .47) - .5)) + gap
    k6 = ((a / (np.pi / 3)) % 1 - .5) * np.pi / 3; q = np.stack([r * np.sin(k6), p[..., 1], r * np.cos(k6)], -1); d = np.minimum(d, bar(q, (0, TH - 2.3, 1.1), (0, TH - .2, 3.6), (.11, .11))); d = np.minimum(d, np.maximum(np.abs(r - 3.6) - .10, np.abs(y + .27) - .10))
    for i in range(20): b = 2.55 - (20 - i) * .235 * 1.0; h = TH * (i + .6) / 20.6; s, c = np.sin(b), np.cos(b); u, w = p[..., 0] * c - p[..., 2] * s, p[..., 0] * s + p[..., 2] * c; d = np.minimum(d, np.minimum(np.maximum(np.maximum(np.abs(u) - .26, np.abs(w - 2.0) - 1.05), np.abs(p[..., 1] - h) - .05), np.maximum(np.hypot(u, w - 2.98) - .04, np.abs(p[..., 1] - h - .45) - .45)))
    return d
TREEHOUSE = House(1.35, 1.15, 1.95, 1.25, -.50, [(.60, 1.32, .30, .30)], lean=.03, seed=11); up_ = lambda f: lambda p: f((p - V(0, TH, 2.2)) * V(1, 1, 1))
# ---- the tram station -----------------------------------------------------------
def platform(p): x, y, z = p[..., 0], p[..., 1], p[..., 2]; d = box(p, (0, .22, 0), (8.0, .24, 1.9), .05) + courses(p, .24, .8) * .7; return np.minimum(d, np.minimum.reduce([box(p, (s * 8.4, .10, 0), (.5, .12, 1.4), .03) for s in (-1, 1)])) + noise(p) * .02
edge_ = lambda p: np.maximum(np.abs(p[..., 1] - .47) - .02, np.maximum(np.abs(p[..., 2] - 1.62) - .10, np.abs(p[..., 0]) - 7.9))
def shelter(p): 
    q = np.stack([np.abs((p[..., 0] + 2.0) % 4.0 - 2.0) + 9 * (np.abs(p[..., 0]) > 5), p[..., 1], p[..., 2]], -1); d = np.minimum.reduce([cap(q, (0, .4, -.5), (0, 3.5, -.5), .09, .07), cap(q, (0, .4, -.5), (0, .9, -.5), .16, .11), ring(q - V(0, 0, -.5), 2.6, .08, .04)])
    for s in (-1, 1): d = np.minimum(d, np.minimum(rope(q, [(0, 2.7, -.5), (0, 3.15, -.5 + s * .35), (0, 3.4, -.5 + s * .95)], [.05, .045, .04], .01, 4), np.hypot(np.hypot(q[..., 1] - 3.05, q[..., 2] + .5 - s * .62) - .20, q[..., 0]) - .025))
    return np.minimum(d, np.minimum.reduce([box(p, (0, 3.47, -.5 + s), (5.0, .06, .05), .01) for s in (-1, 0, 1)]))
s_y = lambda p: 3.62 + .32 * np.abs(p[..., 2] + .5) - .10; shelter_roof = lambda p: np.maximum(np.abs(p[..., 1] - s_y(p) - .02 * np.sin(p[..., 0] * 24)) - .045, np.maximum(np.abs(p[..., 0]) - 5.3, np.abs(p[..., 2] + .5) - 1.75)) * .8
valance = lambda p: np.maximum(np.maximum(np.abs(np.abs(p[..., 2] + .5) - 1.72) - .03, np.abs(p[..., 0]) - 5.3), np.maximum(p[..., 1] - 4.10, 3.80 - .10 * np.abs(np.sin(p[..., 0] / .5 * np.pi)) - p[..., 1])) * .8
board = lambda p: np.minimum(box(p, (0, 2.75, -.42), (1.45, .34, .04), .05), np.maximum(np.hypot(p[..., 0] - 3.0, p[..., 1] - 2.75) - .40, np.abs(p[..., 2] + .42) - .10)); b_rim = lambda p: np.minimum(np.maximum(np.maximum(np.abs(np.maximum(np.abs(p[..., 0]) - 1.45, np.abs(p[..., 1] - 2.75) - .34)) - .035, -9 + 0 * p[..., 0]), np.abs(p[..., 2] + .42) - .07), np.maximum(np.abs(np.hypot(p[..., 0] - 3.0, p[..., 1] - 2.75) - .41) - .05, np.abs(p[..., 2] + .42) - .14))
def b_ink(p):                                      # three waves, an arrow, and the hands of the clock
    x, y = p[..., 0], p[..., 1] - 2.75; w = np.minimum.reduce([np.maximum(np.abs(y - k - .045 * np.sin(x * 11)) * .8 - .026, np.abs(x + .55) - .62) for k in (-.13, 0, .13)]); a = np.minimum(np.maximum(np.abs(y) - .035, np.abs(x - .65) - .35), np.maximum(np.abs(y) + (x - 1.12) * .8 , .86 - x)); c = np.minimum(np.maximum(np.abs(x - 3.0) - .022, np.abs(y - .12) - .13), np.maximum(np.abs(y) - .025, np.abs(x - 3.08) - .10))
    return np.maximum(np.minimum(np.minimum(w, a), c), np.abs(np.abs(p[..., 2] + .42) - np.where(x > 2, .105, .05)) - .012)
rails = lambda p: np.minimum.reduce([np.maximum(np.minimum(np.maximum(np.abs(np.abs(p[..., 2]) - .72) - .035, np.abs(p[..., 1] - .15) - .06), np.maximum(np.abs(np.abs(p[..., 2]) - .72) - .07, np.abs(p[..., 1] - .10) - .015)), np.abs(p[..., 0]) - 1.5)]); ties = lambda p: np.maximum(np.maximum(np.abs((p[..., 0] / .75) % 1 - .5) * .75 - .12, np.abs(p[..., 1] - .03) - .06), np.maximum(np.abs(p[..., 2]) - 1.15, np.abs(p[..., 0]) - 1.5)) + noise(p * 3) * .015
stopper = lambda p: np.minimum.reduce([bar(np.stack([p[..., 0], p[..., 1], np.abs(p[..., 2])], -1), (0, 0, .72), (0, 1.15, .72), (.11, .11)), bar(np.stack([p[..., 0], p[..., 1], np.abs(p[..., 2])], -1), (.95, 0, .72), (0, .95, .72), (.08, .08)), box(p, (-.08, .95, 0), (.12, .20, 1.15), .03)]); stop_band = lambda p: np.maximum(np.abs(box(p, (-.08, .95, 0), (.12, .20, 1.15), .03)) - .012, np.abs(((p[..., 2] + p[..., 1]) / .46) % 1 - .5) * .46 - .115)

def all_():
    G = {}
    for k, v in MILL.parts("mill", .055).items(): G[k] = v
    for k, (v, n, t) in TREEHOUSE.parts("cabin", .045).items(): G[k] = (v + V(0, TH, 2.35), n, t)
    return G
WB = (-.9, -2.1, -2.1), (.9, 2.1, 2.1); FB = (-3.1, -.05, -2.5), (3.1, 6.4, 2.5); GB = (-2.3, -.05, -3.6), (2.3, 4.3, 3.6); DB = (-2, -.05, -2.2), (2, 2.4, 1.5); SB = (-9.0, -.05, -2.4), (9.0, 4.4, 2.1); TB = (-1.4, 0, -1.9), (1.4, 1.2, 1.9)
T = {"wheel": (wheel, *WB, .035), "trough": (trough, (-.75, -.05, -1.6), (.75, 4.05, 1.6), .030), "trough_water": (trough_water, (-.4, 3.7, -1.6), (.4, 3.9, 1.6), .03), "sacks": (sacks, (-.75, -.03, -.35), (.7, .9, .75), .025),
     "forge": (forge, *FB, .040), "forge_roof": (forge_roof, *FB, .045), "forge_stone": (hearth, *FB, .045), "forge_coals": (coals, (-2.1, .7, -1.5), (-.6, 1.15, -.3), .025), "forge_iron": (iron_, (-.3, .5, -1.9), (2.2, 2.5, .7), .020), "forge_block": (block_, (-.2, -.03, -1.9), (2.4, 2.2, .8), .028),
     "green_lead": (green_lead, *GB, .030), "green_base": (green_base, *GB, .040), **{f"green_{k}": (glass_pane(i), *GB, .034) for i, k in enumerate("abcd")},
     "den": (den, *DB, .050), "den_ring": (den_ring, *DB, .035), "den_door": (den_door, *DB, .030), "den_dark": (den_dark, *DB, .028), "den_flue": (den_flue, *DB, .035), "den_blooms": (den_bloom, *DB, .025), "hives": (hives, (-1.45, .45, -.55), (1.45, 1.5, .55), .022), "hives_wood": (hive_wood, (-1.6, -.05, -.6), (1.6, .6, .6), .028),
     "tree": (tree, (-5, -.35, -5), (5, 13.6, 4), .090), "tree_crown": (crown, (-7.6, 5.8, -7.4), (7.4, 17.2, 5.2), .125), "tree_deck": (t_deck, (-4.2, 5.2, -4.2), (4.2, 5.8, 4.2), .050), "tree_frame": (t_frame, (-4.2, -.05, -4.2), (4.2, 6.7, 4.2), .042),
     "station": (platform, *SB, .055), "station_edge": (edge_, (-8.1, .40, 1.4), (8.1, .55, 1.85), .025), "station_iron": (shelter, (-5.4, .35, -2.4), (5.4, 3.7, 1.4), .036), "station_roof": (shelter_roof, *SB, .045), "station_trim": (valance, (-5.5, 3.6, -2.4), (5.5, 4.2, 1.4), .032), "station_board": (board, (-1.6, 2.2, -.7), (3.6, 3.3, -.2), .025), "station_rim": (b_rim, (-1.6, 2.2, -.7), (3.6, 3.3, -.2), .022), "station_ink": (b_ink, (-1.6, 2.2, -.7), (3.6, 3.3, -.2), .012),
     "rails": (rails, (-1.6, -.05, -1.0), (1.6, .3, 1.0), .022), "rails_ties": (ties, (-1.6, -.06, -1.3), (1.6, .15, 1.3), .030), "stopper": (stopper, (-.4, -.05, -1.3), (1.2, 1.3, 1.3), .030), "stopper_band": (stop_band, (-.4, .6, -1.3), (.2, 1.3, 1.3), .022)}
def one(k): return (k, mesh(*T[k])) if k in T else (k, all_())
if __name__ == "__main__":
    import multiprocessing as mp, time
    only = sys.argv[1:]; jobs = [k for k in [*T, "houses"] if not only or k.split("_")[0] in only]; t = time.time()
    with mp.get_context("fork").Pool(4) as pool: made = dict(pool.imap_unordered(one, sorted(jobs, key=lambda k: k not in ("houses", "tree", "tree_frame", "tree_crown", "station")), 1))
    more = made.pop("houses", {}); print(round(time.time() - t), "s"); write_scenery(OUT / ("village_part.glb" if only else "village_more.glb"), {k: m for k, m in {**made, **more}.items() if len(m[2])})
    print("empty:", [k for k, m in {**made, **more}.items() if not len(m[2])])

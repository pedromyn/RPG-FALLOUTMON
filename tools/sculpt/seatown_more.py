"""Sculpts the outskirts of the drowned seaside town into godot/showcase/seatown_more.glb: a bathhouse, market stalls, a wrecked ferry, the soldiers' tents and a rock arch.
Everything stands on y = 0 and faces +Z. A name like "bath_roof" is one part of "bath".
Usage: python tools/sculpt/seatown_more.py [name ...]      (with names it only writes those, to seatown_part.glb)
"""
from seatown import *
from newcomers import glyph
from sculpt import thin
from monsters import chain

mir = lambda p: np.stack([np.abs(p[..., 0]), p[..., 1], np.abs(p[..., 2])], -1)
def hip(p, a, b, y0, H, over=.7):
    """A hipped roof with a hollow slope and raised corners over a floor of half size a, b. Returns (roof, ridges)."""
    q = mir(p); x, y, z = q[..., 0], q[..., 1], q[..., 2]; A, B = a + over, b + over; e, g = A - x, B - z; t = np.clip(np.minimum(e, g) / B, 0, 1); h = y0 + H * t ** 1.35 + .42 * (np.clip(x / A, 0, 1) * np.clip(z / B, 0, 1)) ** 5
    plan = np.maximum(x - A, z - B); u = np.where(e < g, p[..., 2], p[..., 0]); roof = np.maximum(np.abs(y - h - .06) * .72 - .13 - .035 * np.abs(np.sin(u / .30 * np.pi)), plan)
    ridge = np.minimum(np.maximum(np.hypot((e - g) * .7, y - h - .24) - .16, plan - .10), np.maximum(np.hypot(z, y - y0 - H - .24) - .24, x - (A - B) - .25)); edge = np.maximum(np.abs(plan) - .09, np.abs(y - h) - .17); return roof, np.minimum(ridge, edge) * .8
# ---- the bathhouse -------------------------------------------------------
BA, BB, BH = 4.8, 3.3, 3.5; UA, UB, UY = 2.9, 1.9, 6.6; YU = glyph("ゆ", 1.0)
door = lambda p: np.maximum(np.abs(p[..., 0]) - 1.45, np.maximum(-p[..., 1] - 1, p[..., 1] - 2.75))
def b_win(p):
    x, y, z = np.abs(p[..., 0]), p[..., 1], np.abs(p[..., 2]); a = np.maximum(np.maximum(np.abs(x - 3.15) - .85, np.abs(y - 2.15) - .55), np.abs(z - BB) - .25); b = np.maximum(np.maximum(np.abs(z - 1.35) - .75, np.abs(y - 2.15) - .55), np.abs(x - BA) - .25)
    return np.minimum.reduce([a, b, np.maximum(np.maximum(np.abs(((x / 1.4 + .5) % 1 - .5) * 1.4) - .48, np.abs(y - 5.75) - .40), np.maximum(np.abs(z - UB) - .25, x - 2.1))])
def bath(p): q = mir(p); d = np.minimum(np.maximum(np.maximum(q[..., 0] - BA, q[..., 2] - BB), np.abs(q[..., 1] - BH / 2) - BH / 2), np.maximum(np.maximum(q[..., 0] - UA, q[..., 2] - UB), np.abs(q[..., 1] - 5.2) - 1.45)); return smax(smax(d, -b_win(p), .02), -np.maximum(door(p), 2.4 - p[..., 2]), .02) + worn(p)
def bath_wood(p):                                  # beams, dark boards below, and lattices in the windows
    q = mir(p); x, y, z = q[..., 0], q[..., 1], q[..., 2]; w = np.maximum(x - BA, z - BB); u = np.where(x - BA > z - BB, p[..., 2], p[..., 0]); boards = np.maximum(np.abs(w - .03) - .05, np.abs(y - .62) - .62) + .02 * (np.abs((u / .32) % 1 - .5) > .45); boards = np.maximum(boards, -np.maximum(door(p) - .1, -p[..., 2]))
    d = np.minimum(boards, np.maximum(np.abs(w - .03) - .08, np.minimum(np.abs(y - 1.27), np.abs(y - 3.3)) - .09)); d = np.minimum(d, np.maximum(np.maximum(np.abs(x - BA + .12) - .20, np.abs(z - BB + .12) - .20), y - BH))
    d = np.minimum(d, np.maximum(np.maximum(np.abs(x - UA + .1) - .15, np.abs(z - UB + .1) - .15), np.abs(y - 5.2) - 1.4)); d = np.minimum(d, np.maximum(np.maximum(np.abs(((p[..., 0] / .19) % 1) - .5) * .19 - .035, b_win(p)), np.abs(z - np.where(y > 4, UB, BB) + .05) - .04)); d = np.minimum(d, np.maximum(np.maximum(np.abs(((p[..., 2] / .19) % 1) - .5) * .19 - .035, b_win(p)), np.abs(x - BA + .05) - .04))
    for s in (1.62, 2.35): d = np.minimum(d, np.maximum(np.hypot(x - s, p[..., 2] - 4.9) - .13, np.abs(y - 1.6) - 1.6) if s > 2 else np.maximum(np.maximum(np.abs(x - s) - .13, np.abs(p[..., 2] - BB) - .16), np.abs(y - 1.5) - 1.5))
    return np.minimum(d, box(p, (0, 3.18, 4.9), (2.7, .14, .14), .03))
def porch(p): x, y, z = p[..., 0], p[..., 1], p[..., 2]; h = 3.45 + .95 * np.exp(-(x / 1.15) ** 2) + .10 * np.clip(np.abs(x) - 2, 0, 9) ** 2; return h, np.maximum(np.abs(x) - 3.05, np.abs(z - 4.25) - 1.25)
def bath_roof(p): h, pl = porch(p); return np.minimum.reduce([hip(p, BA, BB, BH, 1.35)[0], hip(p, UA, UB, UY, 1.55, .75)[0], np.maximum(np.abs(p[..., 1] - h) * .7 - .10 - .03 * np.abs(np.sin(p[..., 0] / .30 * np.pi)), pl)])
def bath_ridge(p): h, pl = porch(p); return np.minimum.reduce([hip(p, BA, BB, BH, 1.35)[1], hip(p, UA, UB, UY, 1.55, .75)[1], np.maximum(np.abs(p[..., 1] - h + .10) * .7 - .16, np.maximum(np.abs(p[..., 0]) - 3.05, np.abs(p[..., 2] - 5.52) - .07)), L((p - V(0, 3.98, 5.60)) * V(1, 1, 1.6)) - .24])
bath_glass = lambda p: np.maximum(np.minimum(np.maximum(np.abs(np.abs(p[..., 2]) - np.where(p[..., 1] > 4, UB, BB) + .13) - .03, 0 * p[..., 0] - 9), np.abs(np.abs(p[..., 0]) - BA + .13) - .03), b_win(p) - .02)
def cloth_(p): return p[..., 2] - 4.90 - .06 * np.sin(p[..., 0] * 5.5)
def bath_cloth(p): x, y = p[..., 0], p[..., 1]; return np.maximum(np.maximum(np.abs(cloth_(p)) - .035, np.maximum(np.abs(x) - 2.15, np.abs(y - 2.42) - .68)), .035 - np.where(y < 2.75, np.abs((x / 1.075 + .5) % 1 - .5) * 1.075, 9.))
bath_sign = lambda p: np.maximum(np.abs(cloth_(p) - .02) - .045, np.minimum(YU(p[..., 0], p[..., 1] - 2.38), 9.) + .0)
CH = V(-3.2, 0, -2.2); ch = lambda p: np.hypot(p[..., 0] - CH[0], p[..., 2] - CH[2]); cr = lambda y: .98 - .030 * y
chimney = lambda p: smax(np.maximum(ch(p) - cr(p[..., 1]), np.abs(p[..., 1] - 6.5) - 6.5), .45 - ch(p) - .0 * p[..., 1], .02); chim_band = lambda p: np.maximum(np.abs(ch(p) - cr(p[..., 1]) - .02) - .05, np.minimum(np.abs(p[..., 1] - 12.4) - .55, np.abs(p[..., 1] - 10.6) - .28))
lantern = lambda p: (lambda q: smax(ell(q, (2.35, 2.55, 5.25), (.30, .42, .30)) + .012 * np.sin(q[..., 1] * 60), np.abs(q[..., 1] - 2.55) - .36, .02))(np.stack([np.abs(p[..., 0]), p[..., 1], p[..., 2]], -1)); lant_cap = lambda p: (lambda q: np.maximum(np.hypot(q[..., 0] - 2.35, q[..., 2] - 5.25) - .20, np.minimum(np.abs(q[..., 1] - 2.93), np.abs(q[..., 1] - 2.17)) - .05))(np.stack([np.abs(p[..., 0]), p[..., 1], p[..., 2]], -1))
# ---- a market stall ------------------------------------------------------
sag = lambda p: 2.55 - .42 * p[..., 2] * .55 - .10 * np.cos(p[..., 0] / 1.5 * np.pi) ** 2 + .0
aw = lambda p: np.minimum(np.maximum(np.abs(p[..., 1] - sag(p)) - .030, np.maximum(np.abs(p[..., 0]) - 1.6, np.abs(p[..., 2]) - 1.1)), np.maximum(np.maximum(np.abs(p[..., 2] - 1.1) - .03, np.abs(p[..., 0]) - 1.6), np.abs(p[..., 1] - 2.12) - .20 - .09 * np.abs(np.sin(p[..., 0] / .4 * np.pi * .5 * 1.)))) * .85
stall_band = lambda p: np.maximum(np.maximum(np.abs(aw(p)) - .014, -aw(p) - .02), (np.abs((p[..., 0] / .8) % 1 - .5) - .25) * .8)
def stall_wood(p): q = mir(p); d = np.minimum(cap(q, (1.5, 0, 1.0), (1.5, 2.6, 1.0), .06, .05), box(p, (0, .88, .45), (1.6, .05, .55), .02)); return np.minimum.reduce([d, np.maximum(box(p, (0, .44, .85), (1.5, .42, .05), .02), .012 - np.abs((p[..., 0] / .3) % 1 - .5) * .3), box(p, (1.05, .22, 1.75), (.42, .22, .34), .02) + .012 * (np.abs((p[..., 1] / .15) % 1 - .5) > .42)])
def goods(p, k):
    d = FAR(p)
    for i in range(12):
        x = -1.35 + .245 * i; g = i // 4
        for j in range(2):
            c = V(x, 1.02 + .02 * (j % 2), .25 + .36 * j)
            if g == k: d = np.minimum(d, L(p - c) - .115 if k < 2 else np.minimum(ell(p, c, (.09, .07, .20)), np.maximum(np.abs(p[..., 0] - c[0]) - .02 - .5 * np.clip(-(p[..., 2] - c[2]) - .16, 0, .1), np.maximum(np.abs(p[..., 2] - c[2] + .22) - .06, np.abs(p[..., 1] - c[1]) - .05))))
    if k == 0:
        for i in range(7): d = np.minimum(d, L(p - V(.80 + .17 * (i % 4), .46 + .05 * (i // 4), 1.63 + .18 * (i // 4))) - .11)
    return d
# ---- the wrecked ferry, bow towards +Z -------------------------------------
fw = lambda z: 2.7 * np.clip(1 - np.clip((z - 1.5) / 8.0, 0, 1) ** 2.2, 0, 1) * np.clip(1 - .16 * np.clip((-z - 5) / 4, 0, 1), 0, 1); sheer = lambda z: 2.7 + .9 * np.clip(z / 9, 0, 1) ** 2 + .25 * np.clip(-z / 9, 0, 1) ** 2
hl = lambda p: np.maximum((np.abs(p[..., 0]) - fw(p[..., 2]) * np.clip(.55 + .45 * np.clip(p[..., 1] / 1.9, 0, 1) ** .6 + .05 * p[..., 1], 0, 1.2)) * .72, np.maximum(-8.6 - p[..., 2], -p[..., 1]))
tear = lambda p: L((p - V(2.5, 1.25, -1.2)) * V(.55, 1, .75)) - 1.35 + .35 * noise(p * 1.8)
f_hull = lambda p: smax(smax(np.maximum(hl(p), p[..., 1] - sheer(p[..., 2])), -np.maximum(hl(p) + .16, np.minimum(np.abs(p[..., 1] - 1.2) * -1 + 1.0, 9.) * -1 if False else np.maximum(.20 - p[..., 1], np.where(p[..., 1] > 2.2, 2.38 - p[..., 1], p[..., 1] - 2.2))), .03), -tear(p), .04)
f_band = lambda p: np.maximum(np.maximum(np.abs(hl(p)) - .03, -tear(p) + .05), np.minimum(p[..., 1] - .95 - .05 * np.sin(p[..., 2]), np.abs(p[..., 1] - sheer(p[..., 2]) + .42) - .09))
f_rust = lambda p: np.maximum(np.maximum(np.abs(hl(p)) - .045, p[..., 1] - sheer(p[..., 2])), np.minimum(np.maximum(tear(p) - .30 - .25 * noise(p * 2.5), .02 - tear(p)), .33 - noise(p * .9 + 3) + .12 * p[..., 1] * 0 + .28))
CZ = -2.2; f_win = lambda p: np.minimum(np.maximum(np.maximum(np.abs(((p[..., 2] / 1.25 + .5) % 1 - .5) * 1.25) - .40, np.abs(p[..., 1] - 3.95) - .38), np.maximum(np.abs(np.abs(p[..., 0]) - 1.85) - .25, np.abs(p[..., 2] - CZ) - 4.2)), np.maximum(np.maximum(np.abs(((p[..., 0] / .95 + .5) % 1 - .5) * .95) - .36, np.abs(p[..., 1] - 6.0) - .36), np.maximum(np.abs(p[..., 2] - 2.0) - .25, np.abs(p[..., 0]) - 1.35)))
f_cab = lambda p: smax(np.minimum(box(p, (0, 3.75, CZ), (1.85, 1.35, 4.6), .15), box(p, (0, 5.75, .6), (1.45, .95, 1.4), .12)), -f_win(p), .02) + worn(p); f_glass = lambda p: np.maximum(np.minimum(np.abs(np.abs(p[..., 0]) - 1.73) - .03, np.abs(p[..., 2] - 1.88) - .03 + 9 * (p[..., 1] < 5)), f_win(p) - .02)
def f_trim(p):
    x, y, z = np.abs(p[..., 0]), p[..., 1], p[..., 2]; d = np.minimum(box(p, (0, 5.12, CZ), (2.15, .08, 4.95), .04), box(p, (0, 6.76, .6), (1.75, .08, 1.75), .04)); r = np.maximum(np.abs(x - fw(z) * 1.02 + .08) * .7, 0); on = np.abs(z - .2) - 8.4
    d = np.minimum(d, np.maximum(np.minimum(np.hypot(r, y - sheer(z) - .85) - .045, np.hypot(r, y - sheer(z) - .45) - .030), on)); d = np.minimum(d, np.maximum(np.maximum(np.hypot(r, (((z / 1.0) % 1) - .5)) - .035, np.abs(y - sheer(z) - .42) - .45), on)); return np.minimum(d, np.maximum(np.maximum(hl(p) - .06, -hl(p) - .1), np.abs(y - sheer(z)) - .07))
fq = lambda p: tilt(p, (0, 5.2, -4.2), .16); f_fun = lambda p: (lambda q: smax(np.maximum(np.hypot(q[..., 0], q[..., 2] * .75) - .68, np.abs(q[..., 1] - 1.2) - 1.25), -np.maximum(np.hypot(q[..., 0], q[..., 2] * .75) - .55, 1.6 - q[..., 1]), .02))(fq(p)); f_funb = lambda p: (lambda q: np.maximum(np.abs(np.hypot(q[..., 0], q[..., 2] * .75) - .69) - .03, np.abs(q[..., 1] - 1.75) - .28))(fq(p))
f_mast = lambda p: np.minimum.reduce([cap(p, (0, 6.7, .3), (0, 10.2, -.2), .09, .05), cap(p, (-1.1, 9.0, -.05), (1.1, 9.0, -.05), .05, .05), np.hypot(np.hypot(p[..., 0], p[..., 1] - 5.75) - 0, 0) * 0 + 9, cap(p, (0, 2.9, 7.6), (0, 4.9, 8.3), .07, .05)])
f_ring = lambda p: (lambda q: np.hypot(np.hypot(q[..., 1] - 3.0 - .5, q[..., 2] - 3.2) - .34, q[..., 0] - 1.95) - .10)(np.stack([np.abs(p[..., 0]), p[..., 1], np.abs(p[..., 2] - 0) * 0 + p[..., 2] + 2.2], -1))
# ---- the soldiers' camp ----------------------------------------------------
th = lambda p: 2.55 - .04 * np.cos(p[..., 2] * 1.6) * 0 - 1.18 * np.abs(p[..., 0]) - .10 * np.sin(np.abs(p[..., 0]) * 2.0) - .06 * np.cos(p[..., 2] * 2.2)
tent_ = lambda p: np.maximum((p[..., 1] - th(p)) * .65, np.maximum(np.abs(p[..., 2]) - 2.0, -p[..., 1])); flap = lambda p: np.maximum(np.abs(p[..., 0]) - .62 * np.clip(1 - p[..., 1] / 2.05, 0, 1), 1.6 - p[..., 2])
tent = lambda p: smax(smax(tent_(p), -np.maximum(tent_(p) + .07, -9 + 0 * p[..., 0]), .01), -flap(p), .02); tent_band = lambda p: np.maximum(np.abs(tent_(p)) - .02, np.maximum(np.abs(np.abs(p[..., 2]) - 1.25) - .16, .02 - flap(p)))
tent_pole = lambda p: np.minimum.reduce([cap(mir(p), (0, 0, 2.05), (0, 2.85, 2.05), .05, .05), cap(p, (0, 2.62, -2.2), (0, 2.62, 2.2), .05, .05)] + [cap(mir(p), (1.05, 1.32, z), (2.5, 0, z + .3), .014, .014) for z in (.7, 1.9)] + [cap(mir(p), (2.45, -.1, z + .3), (2.55, .22, z + .3), .05, .04) for z in (.7, 1.9)])
def crate(p): q = mir(p - V(0, .5, 0)); q = np.stack([q[..., 0], np.abs(p[..., 1] - .5), q[..., 2]], -1); d = box(p, (0, .5, 0), (.44, .44, .44), .02); m = np.sort(q, -1); return np.minimum(d, np.maximum(np.maximum(.38 - m[..., 1], m[..., 2] - .50), -9.)) 
banner = lambda p: np.maximum(np.abs(p[..., 2] - .10 - .05 * np.sin(p[..., 1] * 3 + p[..., 0] * 2)) - .025, np.maximum(np.abs(p[..., 0]) - .62, np.maximum(p[..., 1] - 4.3, 1.75 + .5 * np.abs(p[..., 0]) / .62 - p[..., 1]))); ban_pole = lambda p: np.minimum(cap(p, (0, 0, 0), (0, 4.8, 0), .06, .05), cap(p, (-.75, 4.35, .06), (.75, 4.35, .06), .045, .045))
ban_ink = lambda p: (lambda u, v: np.maximum(np.minimum.reduce([np.maximum(np.abs(u) + .8 * np.abs(v) - .40, .24 - np.abs(u) - .8 * np.abs(v)), np.maximum(np.abs(u) - .44, np.abs(v + .85) - .07)]), np.abs(p[..., 2] - .10 - .05 * np.sin(p[..., 1] * 3 + p[..., 0] * 2)) - .042))(p[..., 0], p[..., 1] - 3.45)
# ---- the cove --------------------------------------------------------------
def arch_(p): c = np.hypot(p[..., 0] * .92, np.maximum(p[..., 1], 0)); d = np.hypot((c - 4.1 - .35 * np.sin(p[..., 1] * .8 + p[..., 0])) * .85, p[..., 2] - .3 * np.sin(p[..., 1])) - 1.35 - .25 * np.sin(p[..., 0] * 1.3 + 1); return np.maximum(d + noise(p * .8) * .30 + .09 * np.abs(np.sin(p[..., 1] * 3.2 + p[..., 0] * .6)), -p[..., 1] - 1.6) * .8
def spire(p): r = np.hypot(p[..., 0], p[..., 2]); return np.maximum((r - np.interp(p[..., 1], [-2, 0, 2.5, 4.6, 6.4, 7.2], [2.3, 2.1, 1.7, 1.25, .75, .1]).astype(np.float32)) * .8 + noise(p * .7) * .42 * np.clip((7.4 - p[..., 1]) / 3, 0, 1) + .10 * np.abs(np.sin(p[..., 1] * 2.8 + r)), -p[..., 1] - 1.8) * .8
def coral_(p):
    d = FAR(p); r = np.random.default_rng(4)
    for i in range(7):
        a = i * .9; e = V(.55 * np.sin(a), .75 + .3 * (i % 3), .55 * np.cos(a)); d = smin(d, chain(p, [(0, -.1, 0), tuple(e * V(.55, .45, .55)), tuple(e)], [.13, .10, .06], .03), .05)
        for k in range(2): b = e * V(.6 + .1 * k, .5 + .2 * k, .6 + .1 * k); d = smin(d, cap(p, tuple(b), tuple(b + V(*r.uniform(-.25, .25, 3)) * V(1, .4, 1) + V(0, .28, 0)), .07, .045), .04)
    return d
BX = ((-6.3, -.1, -4.6), (6.3, 13.2, 6.1)); FX = ((-3.3, -.1, -9.2), (3.3, 10.4, 9.9))
THINGS_B = {"bath": (BX, .055, {"": bath, "_wood": bath_wood, "_roof": bath_roof, "_ridge": bath_ridge, "_glass": bath_glass, "_cloth": bath_cloth, "_sign": bath_sign, "_chim": chimney, "_band": chim_band, "_lamp": lantern, "_cap": lant_cap}),
    "stall": (((-1.8, -.05, -1.3), (1.8, 2.9, 2.2)), .026, {"": aw, "_band": stall_band, "_wood": stall_wood, "_red": lambda p: goods(p, 0), "_gold": lambda p: goods(p, 1), "_fish": lambda p: goods(p, 2)}),
    "ferry": (FX, .055, {"": f_hull, "_band": f_band, "_rust": f_rust, "_cabin": f_cab, "_glass": f_glass, "_trim": f_trim, "_funnel": f_fun, "_top": f_funb, "_mast": f_mast, "_ring": f_ring}),
    "tent": (((-2.7, -.1, -2.4), (2.7, 3.0, 2.4)), .034, {"": tent, "_band": tent_band, "_pole": tent_pole}), "crate": (((-.55, -.05, -.55), (.55, 1.1, .55)), .022, {"": crate}), "banner": (((-.85, -.1, -.2), (.85, 4.9, .3)), .022, {"": banner, "_pole": ban_pole, "_ink": ban_ink}),
    "arch": (((-6.6, -1.7, -2.4), (6.6, 6.6, 2.4)), .085, {"": arch_}), "spire": (((-3, -1.9, -3), (3, 7.6, 3)), .085, {"": spire}), "coral": (((-.9, -.2, -.9), (.9, 1.8, .9)), .026, {"": coral_})}
FINE = {"_sign": .030, "_wood": .045, "_glass": .045, "_cloth": .045, "_band": .040, "_trim": .040, "_ink": .016, "_ring": .035, "_mast": .035, "_pole": .024}
def one(job): name, part = job; (lo, hi), h, fs = THINGS_B[name]; m = mesh(fs[part], lo, hi, min(h, FINE.get(part, h))); return name + part, thin(fs[part], m, .40)
if __name__ == "__main__":
    import multiprocessing as mp, time
    jobs = [(n, k) for n in THINGS_B if len(sys.argv) < 2 or n in sys.argv[1:] for k in THINGS_B[n][2]]; t = time.time()
    with mp.get_context("fork").Pool(4) as pool: made = dict(pool.imap_unordered(one, jobs, 1))
    print(round(time.time() - t), "s"); write_scenery(OUT / ("seatown_more.glb" if len(sys.argv) < 2 else "seatown_part.glb"), {n + k: made[n + k] for n, k in jobs})

"""Sculpts the way from the first village to the drowned town into godot/showcase/tideline.glb: a rail viaduct and its broken end,
a noodle bar for the side of a stranded tram, a wind pump, a signal, telegraph poles, a scarecrow in a conductor's uniform, sunflowers, reeds and lotus.
Everything stands on y = 0. The line runs along X. A name like "viaduct_trim" is one part of "viaduct".
Usage: python tools/sculpt/tideline.py [name ...]      (with names it only writes those, to tideline_part.glb)
"""
from village import *
import sculpt
from seaside import rope, tilt, ring
from village_more import mir, planks, rnd
from newcomers import turn

X, Y, Z = (lambda p: p[..., 0]), (lambda p: p[..., 1]), (lambda p: p[..., 2])
# ---- the viaduct: one bay is 8 m long, its rails lie at TOP -----------------
TOP, R, SPR = 5.2, 3.05, 1.35
hole = lambda p: arched(X(p), Y(p), R, SPR)
def viaduct(p):
    d = smax(np.maximum(np.maximum(np.abs(X(p)) - 4.0, np.abs(Z(p)) - 1.45), np.maximum(Y(p) - TOP, -3.2 - Y(p))), -hole(p), .08)
    pier_ = np.maximum(np.maximum(np.abs(np.abs(X(p)) - 4.0) - 1.05, np.abs(X(p)) - 4.0), np.maximum(np.abs(Z(p)) - 1.78, np.maximum(Y(p) - .75 + .35 * np.maximum(np.abs(Z(p)) - 1.45, 0), -3.2 - Y(p))))
    return np.minimum(d, pier_) + courses(p, .42, .86) * .8 + noise(p) * .02
def viaduct_trim(p):
    h = hole(p); a = np.arctan2(X(p), Y(p) - SPR); stones = .035 * (np.abs((a / .22) % 1 - .5) > .43)
    d = np.maximum(np.abs(h - .22) - .24, np.maximum(np.abs(np.abs(Z(p)) - 1.47) - .09, SPR - .1 - Y(p))) + stones
    q = np.stack([X(p), Y(p), np.abs(Z(p))], -1); d = np.minimum(d, box(q, (0, TOP - .10, 1.55), (4.0, .12, .20), .03)); rail = box(q, (0, TOP + .62, 1.58), (4.0, .08, .17), .03)
    posts = np.maximum(np.maximum(np.abs((X(p) / .8 + .5) % 1 - .5) * .8 - .13, np.abs(np.abs(Z(p)) - 1.58) - .10), np.abs(Y(p) - TOP - .3) - .32); return np.minimum.reduce([d, rail, np.maximum(posts, np.abs(X(p)) - 4.0)]) + noise(p) * .012
jag = lambda p: X(p) + .9 + .55 * np.sin(Y(p) * 2.6 + np.floor(Z(p) / .6) * 1.7) + .35 * np.sin(Y(p) * 5.3) - .28 * (Y(p) - 3)
broken_ = lambda p: np.maximum(viaduct(p), np.maximum(jag(p), -99.)); broken_trim = lambda p: np.maximum(viaduct_trim(p), jag(p) + .25)
def broken_iron(p):                                # the rails go on and droop; a few rods stick out of the stone
    d = np.full(p.shape[:-1], 9., np.float32)
    for s, l in ((-.72, 2.6), (.72, 1.7)): d = np.minimum(d, rope(p, [(-4, TOP + .14, s), (-1, TOP + .14, s), (.6, TOP + .02, s), (l, TOP - .9 - .3 * l, s * 1.1)], [.055, .05], .01, 4))
    for i in range(6): d = np.minimum(d, rope(p, [(-1.6, 4.0 + .16 * i, -1.1 + .44 * i), (-.3 + .2 * rnd(i), 4.1 + .15 * i, -1.1 + .44 * i), (.35 + .5 * rnd(i + 9), 3.7 + .2 * i, -1.1 + .44 * i)], [.028, .02], .01, 3))
    return d
def stump(p):                                      # a pier that lost its arches
    d = np.maximum(np.maximum(np.abs(X(p)) - 1.0 - .18 * np.clip(.7 - Y(p), 0, 1), np.abs(Z(p)) - 1.55), np.maximum(-3.2 - Y(p), Y(p) - 3.4 - .8 * np.sin(np.floor(X(p) / .5) * 2.1 + 1) - .5 * np.sin(np.floor(Z(p) / .7) * 1.9))); return d * .9 + courses(np.stack([X(p) + Z(p), Y(p), Z(p)], -1), .42, .86) * .8 + noise(p) * .04
stump_trim = lambda p: np.maximum(box(p, (0, .72, 0), (1.22, .13, 1.76), .04), -99.)
# ---- the noodle bar: stands at the tram's side, its wall at z = 0 ---------------
def diner(p):                                      # counter, stools, posts, a shelf of crockery
    q = np.stack([np.abs(X(p)), Y(p), Z(p)], -1); d = np.minimum.reduce([box(p, (0, .98, 1.05), (2.55, .05, .34), .02), np.maximum(box(p, (0, .50, .98), (2.4, .46, .10), .01) + planks(X(p), .3, .02), -9.), bar(q, (2.65, -.4, 1.95), (2.65, 2.55, 1.95), (.07, .07)), box(p, (0, 2.50, 1.95), (2.75, .06, .06), .01), box(p, (0, 1.95, .16), (1.5, .03, .15), .01)])
    k = np.stack([np.abs(np.abs(X(p)) - 1.2) - .60, Y(p), Z(p) - 1.85], -1); k[..., 0] = np.abs(np.abs(X(p)) - 1.25) - .62; r = np.hypot(k[..., 0], k[..., 2]); return np.minimum.reduce([d, cap(k, (0, 0, 0), (0, .60, 0), .05, .05), np.maximum(r - .22, np.abs(Y(p) - .04) - .04)])
diner_seat = lambda p: (lambda r: np.maximum(r - .24, np.abs(Y(p) - .66) - .07) - .02)(np.hypot(np.abs(np.abs(X(p)) - 1.25) - .62, Z(p) - 1.85))
aw = lambda p: 3.05 - .26 * Z(p) - .05 * np.sin(np.clip(Z(p) / 2.3, 0, 1) * np.pi); a_edge = lambda p: np.where(Z(p) > 2.27, np.maximum(aw(p) - .36 - .06 * np.abs(np.sin(X(p) / .56 * np.pi)) - Y(p), Y(p) - aw(p)), np.abs(Y(p) - aw(p)) - .035)
diner_cloth = lambda p: np.maximum(a_edge(p), np.maximum(np.abs(X(p)) - 2.8, np.abs(Z(p) - 1.16) - 1.16)) * .8
diner_band = lambda p: np.maximum(np.abs(diner_cloth(p)) - .014, (np.abs((X(p) / 1.12) % 1 - .5) - .25) * 1.12)
def diner_lamp(p): q = np.stack([np.abs(X(p)) - 2.25, Y(p) - 1.98, Z(p) - 2.0], -1); return np.maximum(ell(q, (0, 0, 0), (.21, .29, .21)), np.abs(q[..., 1]) - .24) + .010 * np.sin(q[..., 1] * 75)
paper = lambda p: np.maximum(ell(p, (0, -.36, 0), (.20, .27, .20)), np.abs(p[..., 1] + .36) - .22) + .010 * np.sin(p[..., 1] * 75); paper_cap = lambda p: np.minimum(np.maximum(np.hypot(X(p), Z(p)) - .11, np.abs(np.abs(Y(p) + .36) - .24) - .03), cap(p, (0, -.12, 0), (0, 0, 0), .012, .012))
def diner_iron(p):                                 # pot, ladle and the caps of the lanterns
    q = np.stack([np.abs(X(p)) - 2.25, Y(p) - 1.98, Z(p) - 2.0], -1); r = np.hypot(X(p) + 1.6, Z(p) - 1.02); d = np.minimum(np.maximum(np.hypot(q[..., 0], q[..., 2]) - .11, np.abs(np.abs(q[..., 1]) - .26) - .03), cap(q, (0, .28, 0), (0, .55, 0), .012, .012)); return np.minimum.reduce([d, np.maximum(np.maximum(r - .27, np.abs(Y(p) - 1.24) - .22), -np.maximum(r - .23, 1.10 - Y(p))), cap(p, (-1.5, 1.2, 1.0), (-1.15, 1.75, .9), .02, .02)])
def diner_bowl(p):
    d = np.full(p.shape[:-1], 9., np.float32)
    for x, z in ((-.65, 1.12), (.62, 1.10), (1.85, 1.12)): q = p - V(x, 1.03, z); r = np.hypot(q[..., 0], q[..., 2]); d = np.minimum(d, np.maximum(np.maximum(r - .09 - .55 * np.sqrt(np.clip(q[..., 1], 0, 1) * .16), np.abs(q[..., 1] - .08) - .08), -np.maximum(r - .13, .12 - q[..., 1])))
    for i in range(8): x = -1.3 + i * .37; q = p - V(x, 1.98, .17); d = np.minimum(d, np.maximum(np.hypot(q[..., 0], q[..., 2]) - .10, np.abs(q[..., 1] - .09 - .05 * rnd(i)) - .09 - .05 * rnd(i)))
    return d
diner_soup = lambda p: np.minimum.reduce([np.maximum(np.hypot(X(p) - x, Z(p) - z) - .165, np.abs(Y(p) - 1.155) - .02) for x, z in ((-.65, 1.12), (.62, 1.10), (1.85, 1.12))] + [np.maximum(np.hypot(X(p) + 1.6, Z(p) - 1.02) - .24, np.abs(Y(p) - 1.38) - .02)])
def diner_noren(p): x = X(p); s = Z(p) - 1.99 - .035 * np.sin(x * 7); return np.maximum(np.maximum(np.abs(s) - .018, np.abs(Y(p) - 2.24) - .22), np.maximum(np.abs(x) - 1.95, .02 - np.abs((x / .78 + .5) % 1 - .5) * .78)) * .9
def noren_ink(p):                                  # a bowl with steam, on the two middle cloths and the outer ones
    x = (X(p) / .78 + .0) % 1 * .78 - .39; y = Y(p) - 2.20; b = np.maximum(np.hypot(x, y) - .13, y); st = np.minimum(np.abs(x - .05 - .02 * np.sin(y * 45)), np.abs(x + .05 - .02 * np.sin(y * 45))) - .013; return np.maximum(np.minimum(b, np.maximum(st, np.abs(y - .085) - .055)), np.maximum(np.abs(Z(p) - 1.99 - .035 * np.sin(X(p) * 7)) - .028, np.abs(X(p)) - 1.95))
# ---- the wind pump ------------------------------------------------------------
PH = 7.2
def pump(p):
    q = mir(p); w = lambda y: .95 - .085 * y; d = bar(q, (w(0), -.8, w(0)), (w(PH), PH, w(PH)), (.055, .055)); m = np.stack([np.abs(X(p)), Y(p), np.abs(Z(p))], -1)
    for i in range(4):
        a, b = i * 1.7 + .1, i * 1.7 + 1.8; d = np.minimum(d, np.minimum(box(m, (0, b, w(b)), (w(b), .035, .03), .01), box(m, (w(b), b, 0), (.03, .035, w(b)), .01)))
        for s in (-1, 1): d = np.minimum(d, np.minimum(bar(m * V(1, 1, 1) if False else np.stack([X(p), Y(p), np.abs(Z(p))], -1), (-s * w(a), a, w(a)), (s * w(b), b, w(b)), (.024, .024)), bar(np.stack([Z(p), Y(p), np.abs(X(p))], -1), (-s * w(a), a, w(a)), (s * w(b), b, w(b)), (.024, .024))))
    return np.minimum.reduce([d, cap(p, (0, -.8, 0), (0, PH + .3, 0), .05, .05), box(p, (0, PH + .3, .1), (.16, .16, .34), .04), cap(p, (0, PH + .3, 0), (0, PH + .35, -1.7), .035, .035)])
pump_tail = lambda p: np.maximum(np.maximum(np.abs(X(p)) - .025, np.abs(Z(p) + 1.95) - .45), np.abs(Y(p) - PH - .35) - .16 - .42 * np.clip((-Z(p) - 1.5) / .9, 0, 1))
def fan(p):                                        # turns round Z, its middle at the origin
    r, a = np.hypot(X(p), Y(p)), np.arctan2(X(p), Y(p)); k = ((a / (np.pi / 8)) % 1 - .5) * np.pi / 8 * r; return np.minimum(np.maximum(np.maximum(np.abs(k) - .28 * r / 1.55, np.abs(r - 1.05) - .50), np.abs(Z(p) + k * .45) - .022), 9.) * .85
fan_rim = lambda p: (lambda r, a: np.minimum.reduce([np.hypot(np.minimum(np.abs(r - 1.30), np.abs(r - .58)), Z(p) + .07) - .028, L(p) - .14, np.maximum(np.maximum(np.abs(((a / (np.pi / 4)) % 1 - .5) * np.pi / 4 * r) - .022, r - 1.3), np.abs(Z(p) + .07) - .02)]))(np.hypot(X(p), Y(p)), np.arctan2(X(p), Y(p)))
# ---- signal, pole, scarecrow ------------------------------------------------------
signal_ = lambda p: np.minimum.reduce([cap(p, (0, -.3, 0), (0, 6.2, 0), .11, .08), box(p, (0, .2, 0), (.28, .22, .28), .04), L(p - V(0, 6.35, 0)) - .16, box(p, (-.22, 5.45, 0), (.14, .20, .12), .03), box(p, (.0, 5.0, .16), (.36, .03, .20), .01)] + [cap(p, (s * .16, .3, .16), (s * .16, 4.9, .16), .02, .02) for s in (-1, 1)] + [cap(p, (-.16, .5 + .36 * i, .16), (.16, .5 + .36 * i, .16), .018, .018) for i in range(13)])
arm_ = lambda p: (lambda q: np.maximum(np.maximum(np.abs(q[..., 1]) - .13 - .05 * np.clip(q[..., 0], 0, 2), np.abs(q[..., 0] - .75) - .80), np.abs(q[..., 2] - .10) - .03))(tilt(p, (0, 5.75, 0), 0, -.12)); arm_band = lambda p: np.maximum(np.abs(arm_(p)) - .012, np.abs(tilt(p, (0, 5.75, 0), 0, -.12)[..., 0] - 1.22) - .10)
signal_lamp = lambda p: L(p - V(-.22, 5.45, .12)) - .10
pole = lambda p: np.minimum.reduce([cap(p, (0, -1.4, 0), (0, 6.6, 0), .13, .09), bar(p, (-.95, 6.1, 0), (.95, 6.1, 0), (.06, .06)), bar(p, (-.70, 5.5, 0), (.70, 5.5, 0), (.06, .06)), bar(np.stack([np.abs(X(p)), Y(p), Z(p)], -1), (0, 5.35, .08), (.62, 6.05, .08), (.025, .025))]) + .008 * np.sin(np.arctan2(X(p), Z(p)) * 7)
pole_cups = lambda p: np.minimum.reduce([(lambda r: np.maximum(r - .075 + .02 * np.sin((Y(p) - y) * 60), np.abs(Y(p) - y - .15) - .09))(np.hypot(np.abs(X(p)) - x, Z(p))) for x, y in ((.85, 6.1), (.45, 6.1), (.60, 5.5))])
scare_wood = lambda p: np.minimum(cap(p, (0, -.3, 0), (.03, 1.9, 0), .05, .045), cap(p, (-1.0, 1.52, .02), (1.0, 1.44, .02), .04, .035)) + .006 * np.sin(Y(p) * 30)
def scare_coat(p):
    q = np.stack([np.abs(X(p)), Y(p), Z(p)], -1); a = np.arctan2(X(p), Z(p)); r = np.hypot(X(p), Z(p) * 1.35); d = np.maximum(r - np.interp(Y(p), [.55, 1.0, 1.35, 1.62, 1.68], [.44, .33, .31, .20, .10]).astype(np.float32) - .025 * np.sin(a * 7), np.maximum(Y(p) - 1.68, .62 + .06 * np.sin(a * 5) - Y(p))); d = smin(d, np.maximum(cap(q, (.18, 1.50, .02), (.80, 1.46, .02), .13, .17), X(q) - .82), .05); return np.maximum(d, -np.maximum(np.abs(X(p)) - .012, .1 - Z(p))) * .85
scare_head = lambda p: np.minimum.reduce([ell(p, (.02, 1.92, .02), (.22, .24, .21)) + .008 * np.sin(np.arctan2(X(p), Z(p)) * 9) * (Y(p) < 1.8)] + [cap(p, (s * .85, 1.46, .02), (s * (1.02 + .05 * i), 1.40 - .06 * i + .05 * s, .06 * i - .05), .018, .012) for s in (-1, 1) for i in range(4)])
scare_ink = lambda p: np.maximum(np.minimum.reduce([L(np.stack([np.abs(X(p) - .02) - .085, Y(p) - 1.94], -1)) - .030, np.maximum(np.abs(np.hypot(X(p) - .02, Y(p) - 1.90) - .09) - .010, Y(p) - 1.87)] + [np.maximum(np.abs(X(p) - .02 - k) - .008, np.abs(Y(p) - 1.815) - .022) for k in (-.05, 0, .05)]), np.maximum(np.abs(ell(p, (.02, 1.92, .02), (.22, .24, .21))) - .016, -Z(p)))
scare_cap = lambda p: (lambda q: np.minimum(np.maximum(np.hypot(X(q), Z(q)) - .225 - .30 * np.clip(Y(q), 0, .13), np.abs(Y(q) - .08) - .08), np.maximum(np.hypot(X(q), Z(q) - .12) - .23, np.abs(Y(q) + .0) - .015)))(tilt(p, (.02, 2.06, .0), -.06, .14))
scare_brass = lambda p: np.minimum.reduce([L(p - V(s * .10, y, .245 + (1.5 - y) * .06)) - .030 for s in (-1, 1) for y in (1.0, 1.18, 1.36)] + [(lambda q: np.maximum(np.maximum(np.hypot(X(q), Z(q)) - .245, .21 - np.hypot(X(q), Z(q))), np.abs(Y(q) - .035) - .022))(tilt(p, (.02, 2.06, .0), -.06, .14))])
# ---- what grows ----------------------------------------------------------------
SUN = [(0, 0, 1.75, .05), (.42, .22, 1.45, .5), (-.40, .18, 1.55, -.4), (.18, -.42, 1.95, .2), (-.30, -.38, 1.30, -.2)]
def sun_at(p, s): q = p - V(s[0] + .06, s[2], s[1] + .10); x, z = turn(q[..., 0], q[..., 2], s[3]); y, z = turn(q[..., 1], z, -.35); return np.stack([x, y, z], -1)
sun_stem = lambda p: np.minimum.reduce([rope(p, [(x, 0, z), (x + .03, h * .6, z), (x + .05, h, z + .03)], [.028, .022], .01, 3) for x, z, h, a in SUN] + [(lambda q: np.maximum(np.maximum(np.hypot(q[..., 0], q[..., 2] * 1.0) - .5, 0) * 0 + ell(q + V(0, .55, 0) * (s * q[..., :1] - .10), (s * .20, 0, .02), (.21, .045, .15)), -9.))(p - V(x + .02, h * f, z)) for x, z, h, a in SUN for s, f in ((1, .45), (-1, .62))])
def sun_petals(p):
    d = np.full(p.shape[:-1], 9., np.float32)
    for s in SUN: q = sun_at(p, s); r, a = np.hypot(X(q), Y(q)), np.arctan2(X(q), Y(q)); d = np.minimum(d, np.maximum(r - .20 - .09 * np.abs(np.cos(a * 6.5)), np.abs(Z(q) - .06 * r / .3) - .014) * .7)
    return d
sun_heart = lambda p: np.minimum.reduce([ell(sun_at(p, s), (0, 0, .015), (.135, .135, .055)) for s in SUN])
RD = [(.55 * rnd(i) * np.sin(i * 2.4), .55 * rnd(i) * np.cos(i * 2.4), 1.1 + .9 * rnd(i + 30), i * 2.4, .15 + .35 * rnd(i + 60)) for i in range(15)]
reeds = lambda p: np.minimum.reduce([rope(p * V(1, 1, 1), [(x, -.6, z), (x + .3 * b * np.sin(a), h * .6, z + .3 * b * np.cos(a)), (x + b * np.sin(a), h, z + b * np.cos(a))], [.034, .030, .010], .005, 3) for x, z, h, a, b in RD])
reeds_top = lambda p: np.minimum.reduce([cap(p, (x + .3 * b * np.sin(a) * 1.6, h * .82, z + .3 * b * np.cos(a) * 1.6), (x + .3 * b * np.sin(a) * 1.8, h * .82 + .26, z + .3 * b * np.cos(a) * 1.8), .055, .050) for x, z, h, a, b in RD[::4]])
LO = [(0, 0, .62, .52, .3), (.85, .3, .36, .42, 1.2), (-.75, .45, .48, .46, -.8), (.25, -.85, .30, .40, 2.6), (-.55, -.65, .70, .36, -2.2)]
def lotus(p):
    d = np.full(p.shape[:-1], 9., np.float32)
    for x, z, h, r, a in LO:
        q = p - V(x, h, z); u = np.hypot(X(q), Z(q)); t = np.arctan2(X(q), Z(q)); d = np.minimum(d, np.maximum(u - r - .02 * np.sin(t * 8), np.abs(Y(q) - .30 * u * u - .02 * np.sin(t * 5 + a) - .05 * X(q)) - .014) * .8); d = np.minimum(d, cap(p, (x * .7, -.7, z * .7), (x, h, z), .022, .018))
    return d
def lotus_bloom(p):
    d = np.full(p.shape[:-1], 9., np.float32)
    for x, z, h in ((.42, .02, .98), (-.25, -.15, 1.12)):
        q = p - V(x, h, z); u, t = np.hypot(X(q), Z(q)), np.arctan2(X(q), Z(q))
        for k, (w, o) in enumerate(((.20, 0), (.13, .4))): d = np.minimum(d, np.maximum(np.abs(u - w * np.sqrt(np.clip(Y(q) / .26, 0, 1))) - .014, np.maximum(-Y(q), Y(q) - .20 - .10 * np.cos((t + o) * 6))) * .7)
    return d
lotus_heart = lambda p: np.minimum.reduce([np.minimum(ell(p, (x, h + .12, z), (.06, .06, .06)), cap(p, (x * .6, -.7, z * .6), (x, h, z), .02, .018)) for x, z, h in ((.42, .02, .98), (-.25, -.15, 1.12))])

VB = (-4.05, -3.2, -2.0), (4.05, 6.0, 2.0); NB = (-2.95, -.45, -.05), (2.95, 3.2, 2.45); UB = (-1.1, -.85, -2.5), (1.1, 7.8, 1.1); CB = (-1.2, -.35, -.55), (1.2, 2.35, .55); RB = (-1.2, -.65, -1.2), (1.2, 2.3, 1.2); OB = (-1.4, -.75, -1.4), (1.4, 1.5, 1.4); SB_ = (-.85, -.05, -.85), (.95, 2.4, .75)
T = {"viaduct": (viaduct, *VB, .060), "viaduct_trim": (viaduct_trim, *VB, .042), "broken": (broken_, *VB, .055), "broken_trim": (broken_trim, *VB, .042), "broken_iron": (broken_iron, (-4, 2.5, -1.4), (3.2, 5.6, 1.6), .028), "stump": (stump, (-1.4, -3.2, -2), (1.4, 5.2, 2), .055), "stump_trim": (stump_trim, (-1.4, .4, -2), (1.4, 1.0, 2), .05),
     "diner": (diner, *NB, .030), "diner_seat": (diner_seat, (-2.3, .5, 1.5), (2.3, .85, 2.2), .022), "diner_cloth": (diner_cloth, *NB, .034), "diner_band": (diner_band, *NB, .030), "diner_lamp": (diner_lamp, *NB, .022), "paper": (paper, (-.25, -.7, -.25), (.25, .02, .25), .020), "paper_cap": (paper_cap, (-.25, -.7, -.25), (.25, .02, .25), .016), "diner_iron": (diner_iron, *NB, .018), "diner_bowl": (diner_bowl, (-1.6, .95, 0), (2.2, 2.3, 1.5), .016), "diner_soup": (diner_soup, (-2, 1.1, .7), (2.2, 1.45, 1.4), .02), "diner_noren": (diner_noren, (-2, 1.95, 1.85), (2, 2.55, 2.15), .016), "diner_ink": (noren_ink, (-2, 1.95, 1.85), (2, 2.55, 2.15), .013),
     "pump": (pump, *UB, .026), "pump_tail": (pump_tail, *UB, .026), "fan": (fan, (-1.65, -1.65, -.25), (1.65, 1.65, .25), .022), "fan_rim": (fan_rim, (-1.65, -1.65, -.25), (1.65, 1.65, .25), .020),
     "signal": (signal_, (-.6, -.35, -.35), (.5, 6.6, .45), .017), "signal_arm": (arm_, (-.3, 5.2, 0), (1.8, 6.4, .2), .018), "signal_band": (arm_band, (-.3, 5.2, 0), (1.8, 6.4, .2), .014), "signal_lamp": (signal_lamp, (-.4, 5.2, 0), (0, 5.7, .3), .014), "pole": (pole, (-1.1, -1.45, -.2), (1.1, 6.75, .2), .028), "pole_cups": (pole_cups, (-1.1, 5.4, -.2), (1.1, 6.5, .2), .016),
     "scare_wood": (scare_wood, *CB, .020), "scare_coat": (scare_coat, *CB, .018), "scare_head": (scare_head, *CB, .014), "scare_ink": (scare_ink, (-.3, 1.7, 0), (.3, 2.2, .3), .008), "scare_cap": (scare_cap, *CB, .015), "scare_brass": (scare_brass, *CB, .013),
     "sun": (sun_stem, *SB_, .020), "sun_petals": (sun_petals, *SB_, .018), "sun_heart": (sun_heart, *SB_, .024), "reeds": (reeds, *RB, .024), "reeds_top": (reeds_top, *RB, .024), "lotus": (lotus, *OB, .022), "lotus_bloom": (lotus_bloom, *OB, .018), "lotus_heart": (lotus_heart, *OB, .022)}
KEEP = {"sun": .06, "sun_petals": .12, "sun_heart": .10, "reeds": .12, "lotus": .16, "fan": .12, "diner_band": .12}     # planted by the hundred, or flat enough to do with less
def one(k): return k, (thin(T[k][0], sculpt.mesh(*T[k]), KEEP[k]) if k in KEEP else mesh(*T[k]))
if __name__ == "__main__":
    import multiprocessing as mp, time
    only = sys.argv[1:]; jobs = [k for k in T if not only or k.split("_")[0] in only]; t = time.time()
    with mp.get_context("fork").Pool(4) as pool: made = dict(pool.imap_unordered(one, sorted(jobs, key=lambda k: k.split("_")[0] not in ("viaduct", "broken", "pump")), 1))
    assert all(len(made[k][2]) for k in made), [k for k in made if not len(made[k][2])]
    print(round(time.time() - t), "s", {k: len(m[2]) for k, m in made.items()}); write_scenery(OUT / ("tideline_part.glb" if only else "tideline.glb"), made)

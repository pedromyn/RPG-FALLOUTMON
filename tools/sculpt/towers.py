"""Sculpts the apartment towers beside the first ruins into godot/showcase/towers.glb: pieces of wall and floor that towers.gd stacks into
blocks of flats, the furniture that was left inside, washing, ivy, stairs, a playground and the gardens on the roofs.

One storey is 3.2 m high and one bay 4 m wide. A piece of wall runs along X from -2 to 2, stands on y = 0 and looks out along +Z.
A name like "win_glass" is one part of "win". Usage: python tools/sculpt/towers.py [name ...]      (with names it only writes those, to towers_part.glb)
"""
from village import *
import sculpt
from seaside import rope, ring
from village_more import mir, planks, rnd
X, Y, Z = (lambda p: p[..., 0]), (lambda p: p[..., 1]), (lambda p: p[..., 2])
least = lambda *a: np.minimum.reduce(a)
H = 3.2
rect = lambda x, y, cx, cy, w, h: np.maximum(np.abs(x - cx) - w, np.abs(y - cy) - h)
# ---- walls ------------------------------------------------------------------------
def slabwall(p, holes=(), jag=None):          # a concrete panel with a joint round its edge and a band under the windows
    x, y, z = X(p), Y(p), Z(p); d = box(p, (0, H / 2, 0), (2.0, H / 2, .13), .01) + .025 * np.clip((np.maximum(np.abs(x) - 1.955, np.abs(y - H / 2) - H / 2 + .045)) / .02, 0, 1); d = np.minimum(d, box(p, (0, .12, .10), (2.0, .12, .10), .02))
    for h in holes: d = np.maximum(d, -rect(x, y, *h))
    return (np.maximum(d, jag(p)) if jag else d) + noise(p * 2.2) * .012
WIN = (0, 1.75, 1.10, .72); DOOR = (-.75, 1.22, .50, 1.12); SIDE = (.80, 1.70, .62, .64)
def frame(p, h, bars=1, t=.05): x, y = X(p), Y(p); r = rect(x, y, *h); d = np.maximum(np.abs(r + .03) - .045, np.abs(Z(p) - .04) - .10); return least(d, *[np.maximum(np.maximum(np.abs(x - h[0] - b) - .030, r), np.abs(Z(p) - .02) - .05) for b in ([0] if bars == 1 else [-h[2] / 3, h[2] / 3])])
win = lambda p: slabwall(p, [WIN]); win_frame = lambda p: least(frame(p, WIN), box(p, (0, .98, .20), (1.24, .045, .13), .015))
win_glass = lambda p: np.maximum(np.maximum(rect(X(p), Y(p), *WIN), np.abs(Z(p)) - .014), -np.maximum(np.hypot((X(p) - .55) * .8, Y(p) - 1.95) - .30 - .10 * np.sin(np.arctan2(X(p) - .55, Y(p) - 1.95) * 7), -9.))
def cloth_(p, cx, w, y0, y1, s): return np.maximum(np.maximum(np.abs(Z(p) + .20 + .035 * np.sin(X(p) * 26 + s)) - .018, np.abs(X(p) - cx) - w), np.maximum(Y(p) - y1, y0 + .05 * np.sin(X(p) * 9 + s) - Y(p))) * .75
win_curtain = lambda p: least(cloth_(p, -.86, .32, .95, 2.50, 0), cloth_(p, .92, .24, 1.35, 2.50, 2))
balc = lambda p: least(slabwall(p, [DOOR, SIDE]), box(p, (0, -.10, .78), (1.75, .10, .72), .02) + noise(p * 2) * .01)
balc_frame = lambda p: least(frame(p, DOOR, 1), frame(p, SIDE, 1))
def balc_rail(p): x = X(p); a = np.abs(x); return least(box(p, (0, 1.02, 1.42), (1.74, .035, .035), .01), box(np.stack([a, Y(p), Z(p)], -1), (1.71, 1.02, .78), (.035, .035, .66), .01), np.maximum(np.abs(np.hypot(((x / .29) % 1 - .5) * .29, Z(p) - 1.42)) - .018, np.maximum(np.maximum(a - 1.74, Y(p) - 1.02), -Y(p))), np.maximum(np.hypot(((Z(p) / .24) % 1 - .5) * .24, a - 1.71) - .018, np.maximum(np.abs(Z(p) - .78) - .66, np.maximum(Y(p) - 1.02, -Y(p)))))
balc_panel = lambda p: np.maximum(np.abs(Z(p) - 1.47 - .012 * np.sin(X(p) * 40)) - .016, np.maximum(np.abs(X(p) - .15) - 1.42, np.abs(Y(p) - .50) - .36))
balc_glass = lambda p: np.maximum(rect(X(p), Y(p), *SIDE), np.abs(Z(p)) - .014)
def jag(p): x, y = X(p), Y(p); a = np.arctan2(y - 1.7, x - .2); r = np.hypot((x - .2) * .85, y - 1.7); return 1.18 + .20 * np.sin(a * 5 + 1) + .13 * np.sin(a * 11) + .05 * np.sin(a * 23) - r
hole = lambda p: slabwall(p, (), lambda p: jag(p) * .7)
def hole_iron(p):
    d = far(p)
    for i in range(11): a = i * .571 + .2; r = 1.42 + .1 * np.sin(i * 3); c = V(.2 + r * np.cos(a) / .85, 1.7 + r * np.sin(a), 0); e = V(.2 + (r - .55 - .2 * rnd(i)) * np.cos(a + .1) / .85, 1.7 + (r - .55) * np.sin(a + .1), .22 * np.sin(i * 2.3)); d = np.minimum(d, cap(p, tuple(c), tuple(e), .016, .013))
    return d
blank = lambda p: slabwall(p); edge = lambda p: np.maximum(slabwall(p), (Y(p) - 1.1 - .55 * np.floor(2.4 * (np.sin(X(p) * 1.7 + .6) + .4 * np.sin(X(p) * 5.1))) / 2.4) * .8)      # what is left of a wall at the top
def floor_(p): return least(box(p, (0, -.15, 0), (2.0, .15, 2.0), .02), box(p, (0, -.34, 0), (2.0, .08, .14), .02)) + noise(p * 1.6) * .012
def torn(p): return np.maximum(floor_(p), (Z(p) - .9 - .45 * np.sin(X(p) * 1.9 + 1) - .22 * np.sin(X(p) * 5.3) - .10 * np.sin(X(p) * 13)) * .75)
torn_iron = lambda p: least(*[rope(p, [(x, -.15, .5), (x + .05, -.15 - .02 * i, 1.4 + .3 * rnd(i)), (x + .12 * np.sin(i * 2), -.42 - .3 * rnd(i + 9), 1.8 + .5 * rnd(i))], [.016, .014], .01, 3) for i, x in enumerate(np.linspace(-1.8, 1.8, 10))])
parapet = lambda p: least(box(p, (0, .42, 0), (2.0, .44, .12), .02), box(p, (0, .89, 0), (2.02, .06, .19), .03)) + noise(p * 2) * .012
# ---- ways up ------------------------------------------------------------------------
def flight(p):                                # iron stairs: from (-2, 0) up to (2, 3.2)
    x, y, z = X(p), Y(p), np.abs(Z(p)); q = np.stack([x, y, z], -1); n = 16; i = np.clip(np.floor((x + 2) / 4 * n), 0, n - 1); d = np.maximum(np.maximum(np.abs(x + 2 - (i + .5) * 4 / n) - .15, z - .72), np.abs(y - (i + 1) * H / n + .02) - .022)
    d = least(d, bar(q, (-2.05, -.08, .74), (2.0, H - .10, .74), (.11, .03)), bar(q, (-2.0, 1.0, .74), (2.0, H + 1.0, .74), (.030, .030))); return least(d, *[cap(q, (-2 + 4 * k / 5, H * k / 5, .74), (-2 + 4 * k / 5, H * k / 5 + 1.0, .74), .02, .02) for k in range(6)])
def landing(p): x, z = X(p), Z(p); g = np.maximum(np.abs(((x / .16) % 1 - .5)) * .16 - .022, np.abs(Y(p) + .03) - .03); return least(np.maximum(g, np.maximum(np.abs(x) - .8, np.abs(z) - 1.6)), np.maximum(np.maximum(np.abs(x) - .84, np.abs(z) - 1.64), np.maximum(np.abs(Y(p) + .05) - .07, -np.maximum(np.abs(x) - .77, np.abs(z) - 1.57))))
rail = lambda p: least(box(p, (0, 1.0, 0), (1.0, .03, .03), .01), box(p, (0, .55, 0), (1.0, .02, .02), .01), *[cap(p, (x, 0, 0), (x, 1.0, 0), .022, .022) for x in (-.97, 0, .97)])
def bridge(p): x = X(p); s = .32 * (1 - (x / 3) ** 2); q = np.stack([x, Y(p) + s, Z(p)], -1); d = np.maximum(box(q, (0, -.03, 0), (3.0, .035, .72), .01), .02 - np.abs((x / .30) % 1 - .5) * .30 * 0 - .5 * (np.abs((x / .30) % 1 - .5) < .44)); return d + .0 * x      # 6 m of planks on ropes
bridge_rope = lambda p: (lambda q: least(*[np.hypot(Y(q) - h - .25 * (X(p) / 3) ** 2 * (h > .1), np.abs(Z(p)) - .74) - .028 + 9 * (np.abs(X(p)) > 3.1) for h in (0, .92)], np.maximum(np.hypot(((X(p) / .6) % 1 - .5) * .6, np.abs(Z(p)) - .74) - .016, np.maximum(np.maximum(Y(q) - .95, -Y(q)), np.abs(X(p)) - 3))))(np.stack([X(p), Y(p) + .32 * (1 - (X(p) / 3) ** 2), Z(p)], -1))
# ---- what was left at home ---------------------------------------------------------------
sofa = lambda p: smin(least(box(p, (0, .30, 0), (.95, .14, .42), .08), box(p, (0, .62, -.34), (.95, .34, .13), .10), box(mir(p) * V(1, 1, 1), (.92, .42, 0), (.13, .22, .42), .10)), least(*[box(p, (x, .47, .06), (.38, .08, .34), .06) for x in (-.40, .40)]), .02)
sofa_pillow = lambda p: least(ell((lambda q: q)(p), (-.58, .72, .0), (.24, .22, .10)), box(p, (.35, .56, .12), (.42, .025, .36), .02) + .01 * np.sin(X(p) * 30)); sofa_leg = lambda p: box(mir(p), (.80, .08, .32), (.05, .09, .05), .01)
fridge = lambda p: least(box(p, (0, .78, 0), (.34, .76, .32), .09)) + .015 * (np.abs(Y(p) - 1.08) < .012); fridge_grip = lambda p: least(box(p, (-.22, .88, .35), (.02, .12, .03), .01), box(p, (-.22, 1.22, .35), (.02, .08, .03), .01), *[box(p, (x, y, .325), (.045, .055, .008), .004) for x, y in ((.10, .92), (.16, .76), (.02, .72))])
cooker = lambda p: least(box(p, (0, .45, 0), (.34, .44, .32), .03), box(p, (0, 1.02, -.30), (.34, .14, .02), .02)); cooker_dark = lambda p: least(box(p, (0, .40, .32), (.25, .20, .012), .03), *[np.maximum(np.hypot(X(p) - x, Z(p) - z) - .10, np.abs(Y(p) - .905) - .015) for x in (-.16, .16) for z in (-.14, .14)], *[np.maximum(np.hypot(X(p) - x, Y(p) - .77) - .028, np.abs(Z(p) - .34) - .02) for x in (-.24, -.12, 0, .12, .24)])
tub = lambda p: smax(smax(ell(p, (0, .52, 0), (.92, .52, .46)), Y(p) - .56, .02), -ell(p, (0, .58, 0), (.82, .44, .37)), .02); tub_iron = lambda p: least(*[ell(np.abs(p) * V(1, 1, 1), (.58, .06, .26), (.07, .08, .07))], rope(p, [(.86, .5, 0), (.90, .9, 0), (.70, .92, 0)], [.022, .022], .02, 4), np.abs(L(p - V(.80, .74, 0)) - .0) - .04)
tub_fill = lambda p: smax(ell(p, (0, .52, 0), (.80, .44, .36)), Y(p) - .50 - .03 * np.sin(X(p) * 7) * np.sin(Z(p) * 9), .02)
bed = lambda p: least(box(p, (0, .30, 0), (.72, .10, 1.0), .03), box(p, (0, .55, -1.0), (.74, .45, .05), .05), box(p, (0, .38, 1.0), (.74, .26, .05), .05)); bed_sheet = lambda p: least(box(p, (0, .47, .02), (.68, .09, .94), .07), box(p, (.0, .60, -.70), (.40, .07, .20), .06)); bed_quilt = lambda p: np.maximum(box(p, (0, .50, .28), (.75, .12, .68), .07) + .012 * np.cos(X(p) * 14) * np.cos(Z(p) * 14), .16 - Y(p))
telly = lambda p: least(box(p, (0, .78, 0), (.36, .27, .24), .07), box(p, (0, .26, 0), (.44, .24, .24), .02), *[cap(p, (0, 1.05, -.05), (s * .24, 1.45, -.05), .010, .008) for s in (-1, 1)]); telly_glass = lambda p: box(p, (-.06, .79, .225), (.23, .19, .02), .06)
def shelf(p): d = np.maximum(box(p, (0, 1.0, 0), (.55, 1.0, .17), .01), -np.maximum(np.maximum(np.abs(X(p)) - .50, np.abs(((Y(p) - .05) / .39) % 1 - .5) * .39 - .175), -.13 - Z(p))); return d
def books(p, k):
    d = far(p); n = 0
    for r in range(5):
        x = -.46
        while x < .30 + .15 * rnd(r + 5): w = .022 + .02 * rnd(n); h = .11 + .05 * rnd(n + 40); n += 1; d = np.minimum(d, box(p, (x + w, .08 + .39 * r + h, .02), (w * .9, h, .10), .004)) if n % 3 == k else d; x += 2 * w + .003
    return d
stool = lambda p: least(np.maximum(np.hypot(X(p), Z(p)) - .20, np.abs(Y(p) - .46) - .03), *[cap(p, (.10 * np.cos(a), .44, .10 * np.sin(a)), (.20 * np.cos(a), 0, .20 * np.sin(a)), .02, .02) for a in (0, 2.09, 4.19)]); desk = lambda p: least(box(p, (0, .74, 0), (.60, .03, .42), .02), bar(mir(p), (.52, 0, .34), (.52, .74, .34), (.035, .035)))
stand = lambda p: least(np.maximum(np.hypot(X(p), Z(p)) - .16, np.abs(Y(p) - .02) - .02), cap(p, (0, 0, 0), (0, 1.35, 0), .018, .018)); stand_shade = lambda p: np.maximum(np.abs(np.hypot(X(p), Z(p)) - .24 + .35 * (Y(p) - 1.38)) - .012, np.abs(Y(p) - 1.42) - .16); frames = lambda p: least(*[np.maximum(np.abs(rect(X(p), Y(p), *f)) - .025, np.abs(Z(p)) - .025) for f in ((-.5, 1.7, .22, .28), (.10, 1.85, .24, .17), (.55, 1.55, .16, .22))])
frames_art = lambda p: least(*[np.maximum(rect(X(p), Y(p), *f), np.abs(Z(p)) - .010) for f in ((-.5, 1.7, .22, .28), (.10, 1.85, .24, .17), (.55, 1.55, .16, .22))])
# ---- washing: hangs from y = 0 along X ----------------------------------------------------
sway = lambda p, s: Z(p) - .06 * np.sin(X(p) * 3 + s) * np.clip(-Y(p), 0, 1) - .05 * np.sin(Y(p) * 4 + s) * np.clip(-Y(p), 0, 1)
sheet = lambda p: np.maximum(np.maximum(np.abs(sway(p, 0)) - .016, np.abs(X(p)) - .75), np.maximum(Y(p) - .02, -1.35 - .04 * np.sin(X(p) * 6) - Y(p))) * .8
def shirt(p): x, y = np.abs(X(p)), Y(p); body_ = np.maximum(x - .27, np.maximum(y, -.72 - y)); arm = np.maximum(np.abs((x - .40) * .5 + (y + .20) * .86) - .30, np.abs((x - .36) * .86 - (y + .20) * .5) - .11); return np.maximum(np.maximum(least(body_, np.maximum(arm, y)), .09 - np.hypot(X(p), y)), np.abs(sway(p, 1)) - .022) * .75
def slacks(p): x, y = np.abs(X(p)), Y(p); return np.maximum(np.maximum(np.maximum(np.abs(x - .13 + .06 * np.clip(y, -1, 0)) - .115, y), -.95 - y), np.abs(sway(p, 2)) - .024) * .8
def socks(p): d = far(p); return least(*[np.maximum(least(np.maximum(np.abs(X(p) - c) - .045, np.maximum(Y(p), -.26 - Y(p))), np.maximum(np.abs(X(p) - c - .05) - .095, np.abs(Y(p) + .26) - .045)), np.abs(sway(p, 3)) - .020) for c in (-.42, -.14, .16, .42)])
# ---- green ------------------------------------------------------------------------------
def ivy(p):                                   # a curtain of ivy, 2.4 m wide, hanging 3 m down from y = 0
    d = far(p)
    for i in range(9): x = -1.1 + .275 * i; l = 1.3 + 1.7 * rnd(i + 3); d = np.minimum(d, np.hypot(np.hypot(X(p) - x - .10 * np.sin(Y(p) * 3 + i), Z(p) - .05) - .0, 0 * X(p)) - .16 - .05 * np.sin(Y(p) * 7 + i * 2) + 9 * np.clip(-l - Y(p), 0, 1) * .3)
    return (np.maximum(np.maximum(d, Y(p) - .12), -9.) + lumps(p, .085, 5.5)) * .65
ivy_bloom = lambda p: least(*[(lambda c: L(p - V(*c)) - .055)((-1.1 + 2.2 * rnd(i), -.2 - 2.0 * rnd(i + 30), .24)) for i in range(12)])
boxbed = lambda p: np.maximum(box(p, (0, .28, 0), (1.5, .28, .60), .02) + planks(Y(p), .19, .012), -box(p, (0, .50, 0), (1.42, .25, .52), .02)); boxbed_soil = lambda p: box(p, (0, .36, 0), (1.42, .10, .52), .02) + lumps(p, .03, 7.)
def rows_(p): return least(*[smin(L((p - V(x, .74 + .1 * rnd(i), z)) * V(1, .8, 1)) - .20, cap(p, (x, .4, z), (x, 1.0, z), .02, .02), .05) for i, (x, z) in enumerate([(a, b) for a in (-1.15, -.70, -.23, .23, .70, 1.15) for b in (-.25, .25)])]) + lumps(p, .07, 8.)
boxbed_leaf = lambda p: rows_(p) * .75; boxbed_fruit = lambda p: least(*[L(p - V(x + .17 * np.cos(i * 2.4), .62 + .28 * rnd(i + 7), z + .19 * np.sin(i * 2.4))) - .062 for i, (x, z) in enumerate([(a, b) for a in (-1.15, -.70, -.23, .23, .70, 1.15) for b in (-.25, .25)] * 2)]); boxbed_cane = lambda p: least(*[cap(p, (x, .3, z), (x, 1.45, z), .015, .015) for x in (-1.15, -.23, .70) for z in (-.25, .25)])
def cistern(p): r = np.hypot(X(p), Z(p)); a = np.arctan2(X(p), Z(p)); return np.maximum(r - 1.15 + .02 * (np.abs((a / .26) % 1 - .5) > .45), np.abs(Y(p) - 3.0) - 1.1)
cistern_iron = lambda p: least(*[np.maximum(np.abs(np.hypot(X(p), Z(p)) - 1.17) - .03, np.abs(Y(p) - y) - .05) for y in (2.2, 3.0, 3.8)], *[bar(mir(p), (.80, 0, .80), (.72, 1.9, .72), (.07, .07))], box(p, (0, 1.85, 0), (1.05, .06, 1.05), .01), *[bar(np.stack([X(p), Y(p), np.abs(Z(p))], -1), (-.78, .2, .78), (.74, 1.75, .74), (.03, .03))], *[bar(np.stack([Z(p), Y(p), np.abs(X(p))], -1), (-.78, .2, .78), (.74, 1.75, .74), (.03, .03))])
cistern_roof = lambda p: np.maximum((Y(p) - 4.95 + .78 * np.hypot(X(p), Z(p))) * .78, np.maximum(4.02 - Y(p), np.hypot(X(p), Z(p)) - 1.36)) - .01 * np.sin(np.arctan2(X(p), Z(p)) * 16)
aerial = lambda p: least(cap(p, (0, 0, 0), (0, 2.9, 0), .03, .022), cap(p, (-.6, 2.7, 0), (.7, 2.8, 0), .018, .018), *[cap(p, (x, 2.7 + .077 * (x + .6), -.35 + .1 * i), (x, 2.7 + .077 * (x + .6), .35 - .1 * i), .012, .012) for i, x in enumerate((-.55, -.25, .05, .35, .65))], cap(p, (0, 1.9, 0), (.34, 1.9, .1), .02, .02)); dish = lambda p: (lambda q: np.maximum(np.abs(L(q - V(0, 0, .62)) - .72) - .015, Z(q) - .14))(p - V(.38, 1.9, .42)) 
# ---- the yard ---------------------------------------------------------------------------
swing = lambda p: (lambda q: least(cap(q, (1.7, 0, .85), (1.5, 2.4, 0), .045, .045), cap(p, (-1.5, 2.4, 0), (1.5, 2.4, 0), .045, .045)))(mir(p)); swing_seat = lambda p: least(box(p, (-.65, .52, 0), (.24, .025, .11), .01), (lambda c, s: np.maximum(np.maximum(np.abs((X(p) - .65) * c + (Y(p) - .40) * s) - .24, np.abs((Y(p) - .40) * c - (X(p) - .65) * s) - .025), np.abs(Z(p)) - .11))(np.cos(.5), np.sin(.5))); swing_chain = lambda p: least(cap(p, (-.87, .53, 0), (-.87, 2.4, 0), .014, .014), cap(p, (-.43, .53, 0), (-.43, 2.4, 0), .014, .014), cap(p, (.86, .52, 0), (.87, 2.4, 0), .014, .014), cap(p, (.43, 2.4, 0), (.44, 1.1, .05), .014, .014))
def whale(p):                                 # a slide in the shape of a whale: in at the tail, out at its mouth
    d = smin(ell(p, (0, .95, .1), (.95, 1.0, 1.55)), cap(p, (0, 1.2, -1.1), (0, 2.0, -2.1), .48, .20), .35); d = smin(d, least(*[ell(p, (s * .42, 2.15, -2.25), (.42, .10, .24)) for s in (-1, 1)]), .10); d = smin(d, ell(np.stack([np.abs(X(p)), Y(p), Z(p)], -1), (1.05, .45, .2), (.42, .10, .30)), .08); mouth = np.maximum(np.abs(X(p)) - .62, np.maximum(np.abs(Y(p) - .72 + .28 * (Z(p) - 1)) - .40, -Z(p) - .1)); return smax(smax(d, -mouth, .06), -Y(p), .02)
whale_slide = lambda p: np.maximum(np.maximum(np.abs(X(p)) - .56, np.abs(Y(p) - np.clip(.62 - .36 * (Z(p) - .3), .10, 2)) - .05), np.abs(Z(p) - 1.25) - 1.45); whale_eye = lambda p: least(*[L(p - V(s * .80, 1.18, .80)) - .13 for s in (-1, 1)]); whale_pupil = lambda p: least(*[L(p - V(s * .885, 1.20, .86)) - .068 for s in (-1, 1)])
whale_spray = lambda p: least(cap(p, (0, 1.85, .1), (0, 2.35, .1), .035, .035), *[rope(p, [(0, 2.3, .1), (s * .25, 2.75, .1), (s * .52, 2.35, .1)], [.035, .035], .03, 5) for s in (-1, 1)])
post_ = lambda p: least(box(p, (0, .95, 0), (.92, .62, .16), .03), box(mir(p), (.80, .2, 0), (.05, .30, .06), .01), box(p, (0, 1.62, .04), (1.02, .05, .26), .02)); post_doors = lambda p: np.maximum(np.maximum(np.abs((X(p) / .44) % 1 - .5) * .44 - .19, np.abs(((Y(p) - .38) / .29) % 1 - .5) * .29 - .115), np.maximum(np.abs(Z(p) - .165) - .016, np.maximum(np.abs(X(p)) - .88, np.abs(Y(p) - .96) - .58)))
post_slot = lambda p: np.maximum(np.maximum(np.abs((X(p) / .44) % 1 - .5) * .44 - .10, np.abs(((Y(p) - .38) / .29) % 1 - .5) * .29 - .014), np.maximum(np.abs(Z(p) - .182) - .008, np.maximum(np.abs(X(p)) - .88, np.abs(Y(p) - .96) - .58)))
def digits(p, n):                              # a number painted on the end wall, 3.4 m tall
    x, y = X(p), Y(p); a = np.arctan2(x, y - .75)
    if n == 3: d = least(*[np.abs(np.hypot(x, y - c) - .62) - .17 + 9 * np.clip(-(x + .30), 0, 1) for c in (2.45, 1.05)])
    elif n == 7: d = least(rect(x, y, 0, 3.05, .85, .17), np.maximum(np.abs((x - .68) * .93 - (y - 3.0) * .36) - .18, np.abs(y - 1.75) - 1.3))
    else: d = least(np.maximum(np.abs(x - .35) - .17, np.abs(y - 1.8) - 1.4), rect(x, y, 0, 1.2, .85, .17), np.maximum(np.abs((x + .22) * .92 - (y - 2.2) * .40) - .17, np.abs(y - 2.1) - 1.05))
    return np.maximum(d, np.abs(Z(p)) - .02) + .05 * np.clip(noise(p * 2.4) - .35, 0, 1)

A = (-2.15, -.45, -.35), (2.15, 3.35, .45); BB = (-2.1, -.35, -.35), (2.1, 3.35, 1.6); F = (-2.1, -1.0, -2.1), (2.1, .15, 2.5); W = (-.9, -1.5, -.3), (.9, .1, .3)
T = {"win": (win, *A, .045), "win_frame": (win_frame, *A, .032), "win_glass": (win_glass, (-1.2, .9, -.1), (1.2, 2.6, .1), .022), "win_curtain": (win_curtain, (-1.3, .8, -.32), (1.3, 2.6, -.08), .022), "balc": (balc, *BB, .045), "balc_frame": (balc_frame, *A, .032), "balc_rail": (balc_rail, *BB, .024), "balc_panel": (balc_panel, (-1.4, .05, 1.38), (1.7, .95, 1.56), .020), "balc_glass": (balc_glass, (.1, 1.0, -.1), (1.5, 2.4, .1), .025),
     "hole": (hole, *A, .042), "hole_iron": (hole_iron, *A, .020), "blank": (blank, *A, .055), "edge": (edge, *A, .050), "slab": (floor_, *F, .060), "torn": (torn, *F, .055), "torn_iron": (torn_iron, *F, .020), "parapet": (parapet, (-2.1, -.1, -.3), (2.1, 1.05, .3), .045),
     "flight": (flight, (-2.3, -.3, -.95), (2.2, 4.4, .95), .028), "landing": (landing, (-.95, -.2, -1.75), (.95, .1, 1.75), .028), "rail": (rail, (-1.1, -.05, -.1), (1.1, 1.1, .1), .020), "bridge": (bridge, (-3.1, -.5, -.85), (3.1, .1, .85), .032), "bridge_rope": (bridge_rope, (-3.15, -.45, -.85), (3.15, 1.35, .85), .024),
     "sofa": (sofa, (-1.15, -.05, -.55), (1.15, 1.05, .5), .024), "sofa_pillow": (sofa_pillow, (-.9, .4, -.3), (.85, 1.0, .55), .018), "sofa_leg": (sofa_leg, (-.9, -.05, -.42), (.9, .2, .42), .02), "fridge": (fridge, (-.45, -.05, -.4), (.45, 1.65, .4), .024), "fridge_grip": (fridge_grip, (-.3, .6, .28), (.3, 1.35, .42), .010), "cooker": (cooker, (-.4, -.05, -.4), (.4, 1.2, .4), .024), "cooker_dark": (cooker_dark, (-.35, .15, -.3), (.35, .98, .40), .013),
     "tub": (tub, (-1, -.05, -.55), (1, .7, .55), .022), "tub_iron": (tub_iron, (-1.05, -.05, -.55), (1.05, 1.05, .55), .016), "tub_fill": (tub_fill, (-.95, .1, -.5), (.95, .62, .5), .03), "bed": (bed, (-.85, .1, -1.15), (.85, 1.1, 1.15), .026), "bed_sheet": (bed_sheet, (-.8, .3, -1.05), (.8, .75, 1.05), .024), "bed_quilt": (bed_quilt, (-.85, .1, -.5), (.85, .7, 1.05), .024), "telly": (telly, (-.55, -.05, -.35), (.55, 1.55, .35), .020), "telly_glass": (telly_glass, (-.35, .5, .15), (.25, 1.1, .3), .015),
     "shelf": (shelf, (-.65, -.05, -.25), (.65, 2.1, .25), .022), **{f"shelf_{n}": (lambda p, k=k: books(p, k), (-.6, 0, -.2), (.6, 2.05, .2), .011) for k, n in enumerate(("red", "blue", "cream"))}, "stool": (stool, (-.3, -.05, -.3), (.3, .55, .3), .016), "desk": (desk, (-.7, -.05, -.5), (.7, .85, .5), .020), "stand": (stand, (-.2, -.05, -.2), (.2, 1.4, .2), .014), "stand_shade": (stand_shade, (-.4, 1.2, -.4), (.4, 1.65, .4), .014), "frames": (frames, (-.85, 1.2, -.05), (.85, 2.15, .05), .012), "frames_art": (frames_art, (-.8, 1.2, -.05), (.8, 2.1, .05), .015),
     "sheet": (sheet, *W, .018), "shirt": (shirt, *W, .016), "slacks": (slacks, *W, .016), "socks": (socks, *W, .013), "ivy": (ivy, (-1.7, -3.5, -.35), (1.7, .4, .5), .045), "ivy_bloom": (ivy_bloom, (-1.3, -2.4, .1), (1.3, 0, .4), .025), "boxbed": (boxbed, (-1.6, -.05, -.7), (1.6, .65, .7), .032), "boxbed_soil": (boxbed_soil, (-1.5, .2, -.6), (1.5, .55, .6), .05), "boxbed_leaf": (boxbed_leaf, (-1.6, .3, -.7), (1.6, 1.25, .7), .030), "boxbed_fruit": (boxbed_fruit, (-1.6, .5, -.7), (1.6, 1.1, .7), .022), "boxbed_cane": (boxbed_cane, (-1.3, .25, -.35), (.85, 1.5, .35), .013),
     "cistern": (cistern, (-1.3, 1.8, -1.3), (1.3, 4.2, 1.3), .045), "cistern_iron": (cistern_iron, (-1.3, -.05, -1.3), (1.3, 4.0, 1.3), .032), "cistern_roof": (cistern_roof, (-1.5, 3.9, -1.5), (1.5, 5.1, 1.5), .045), "aerial": (aerial, (-.75, -.05, -.45), (.85, 3.0, .45), .014), "aerial_dish": (dish, (-.4, 1.1, .1), (1.2, 2.7, .8), .022),
     "swing": (swing, (-1.85, -.05, -1), (1.85, 2.55, 1), .024), "swing_seat": (swing_seat, (-1, .2, -.15), (1, .65, .15), .014), "swing_chain": (swing_chain, (-1, .45, -.05), (1, 2.45, .1), .010), "whale": (whale, (-1.6, -.05, -2.7), (1.6, 2.4, 1.8), .045), "whale_slide": (whale_slide, (-.65, 0, -.3), (.65, 1.1, 2.8), .030), "whale_eye": (whale_eye, (-1, 1, .6), (1, 1.4, 1), .02), "whale_pupil": (whale_pupil, (-1, 1.1, .75), (1, 1.3, 1), .015), "whale_spray": (whale_spray, (-.6, 1.8, 0), (.6, 2.8, .2), .018),
     "mail": (post_, (-1.1, -.1, -.3), (1.1, 1.75, .4), .026), "mail_doors": (post_doors, (-.95, .35, .1), (.95, 1.6, .22), .014), "mail_slot": (post_slot, (-.95, .35, .15), (.95, 1.6, .22), .009), **{f"no{n}": (lambda p, n=n: digits(p, n), (-1.1, .2, -.06), (1.1, 3.4, .06), .03) for n in (3, 4, 7)}}
KEEP = {k: .10 for k in ("win", "balc", "blank", "slab", "torn", "parapet", "edge", "hole", "win_frame", "balc_frame", "bridge", "whale")} | {"win_glass": .05, "balc_glass": .05, "balc_rail": .06, "balc_panel": .10, "win_curtain": .14, "ivy": .10, "flight": .10, "landing": .15, "rail": .06, "torn_iron": .15, "hole_iron": .15, "frames_art": .05, "tub_fill": .1, "bridge_rope": .15, "boxbed_leaf": .16, "ivy_bloom": .2}
def one(k): return k, (thin(T[k][0], sculpt.mesh(*T[k]), KEEP.get(k, .22)))
if __name__ == "__main__":
    import multiprocessing as mp, time
    only = sys.argv[1:]; jobs = [k for k in T if not only or k.split("_")[0] in only]; t = time.time(); size = lambda k: -np.prod((np.array(T[k][2]) - T[k][1]) / T[k][3])
    with mp.get_context("fork").Pool(4) as pool: made = dict(pool.imap_unordered(one, sorted(jobs, key=size), 1))
    print(round(time.time() - t), "s", {k: len(m[2]) for k, m in made.items()}); empty = [k for k in made if not len(made[k][2])]; assert not empty, empty
    write_scenery(OUT / ("towers_part.glb" if only else "towers.glb"), made)

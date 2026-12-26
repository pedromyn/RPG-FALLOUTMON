"""Sculpts Perene, the fourth of the ten aspects (Netzach, Eternity: what lasts, and cannot let go): a stag that died long ago and never stopped walking. Its legs and face are worn down to the bone; the violet ice grows out of it and keeps whatever it touches.
Houses, a boat and a string of flags hang in its antlers, as they were on the day it took them. When it opens, the ice over its chest bursts and shows a heart that still beats, and its past and its future look out beside its head.
In units of ten metres, with the ground at 0. Writes godot/showcase/perene.glb. Usage: python tools/sculpt/perene.py
"""
from aspect import *

a = Aspect("perene"); a.bone("root", None, (0, 0, 0)); a.bone("body", "root", (0, 3.9, 0)); rng = np.random.default_rng(4); ICE = ("ice", "ice_b", "ice_c")
NK, HD = V(0, 4.75, 1.45), V(0, 5.95, 2.45); a.bone("neck", "body", NK); a.bone("neck2", "neck", (0, 5.35, 1.98)); a.bone("head", "neck2", HD); a.bone("jaw", "head", HD + V(0, -.28, .10))
flow = follow(["body", "neck", "neck2", "head"], [(0, 4.0, .3), NK, (0, 5.35, 1.98), HD, HD + V(0, 0, .3)], .4)

# ---- body: a lean deer with a heavy mane ------------------------------------------------------------------
def trunk(p):
    d = smin(ell(p, (0, 4.02, .85), (.80, 1.10, 1.05)), ell(p, (0, 4.18, -1.35), (.66, .74, .86)), .75); d = smin(d, cap(p, (0, 4.62, .75), (0, 4.60, -1.2), .50, .46), .40); d = smin(d, cap(p, (0, 3.95, .6), (0, 4.02, -1.2), .60, .52), .30); d = smin(d, cap(p, (0, 4.5, 1.2), (0, 5.85, 2.35), .60, .36), .30)
    q = sx(p); d = smin(d, ell(q, (.52, 3.72, 1.05), (.36, .72, .48)), .22); return smin(d, ell(q, (.42, 3.85, -1.55), (.36, .78, .56)), .22)
mane = lambda p: fur(turn_(p, 0, 1.4, .95), p[..., 1] + .55 * p[..., 2], .34, .66, .27) * ss(.15, .85, p[..., 2]) * ss(3.0, 3.6, p[..., 1])
wool = lambda p: fur(turn_(p, 0, 0, 1.1) + p[..., 2] * .8, p[..., 1] - p[..., 2] * .30, .26, .40, .065) * ss(.9, .1, p[..., 2])
CH, CR = V(0, 3.72, 1.55), .62                     # the hole in its chest
hole = lambda p: ell(p, CH + V(0, .02, .25), (.56, .74, 1.05))
hide = lambda p: smax(trunk(p) - mane(p) - wool(p), -hole(p), .05)
a.shape("fur", hide, (-1.4, 2.4, -2.6), (1.4, 6.4, 3.0), .034, flow, .45)
a.shape("flesh", lambda p: smax(np.abs(hole(p) + .02) - .035, trunk(p) + .04, .02), (-1, 2.6, .3), (1, 4.8, 3.0), .034, flow)
snow_on = lambda p: (hide(p + V(0, .05, 0)) + .0, )[0]
a.shape("snow", lambda p: smax(np.maximum(hide(p) - .045, -(hide(p) + .06)), 4.72 + .16 * np.sin(p[..., 2] * 5) * np.sin(p[..., 0] * 6 + 1) + .9 * np.abs(p[..., 0]) - p[..., 1] + 9 * (p[..., 2] > 1.35), .03), (-1, 4.2, -2.4), (1, 5.4, 1.5), .036, flow)
a.shape("fur", lambda p: rope(p, [(0, 4.45, -2.05), (0, 4.35, -2.45), (0, 3.95, -2.62)], [.20, .22, .03], .05, 5) - fur(turn_(p, 0, -2.3, .3), p[..., 1], .14, .28, .05), (-.4, 3.7, -2.9), (.4, 4.8, -1.9), .026, "body")
# ribs that show in the hole, and the heart
for i in range(4): y = 4.22 - i * .30; a.shape("bone", lambda p, y=y, i=i: rope(p, [(.62, y + .10, 1.05), (.60, y, 1.55), (.40, y - .08, 1.94), (.10, y - .12, 2.05)], [.075, .075, .065, .05], .02, 5) - rough(p, .006, .5), (0, 2.8, .9), (.85, 4.6, 2.3), .024, "rib_", both=True)
for s, m_ in (("l", 1), ("r", -1)): a.bone("rib_" + s, "body", (m_ * .55, 3.8, 1.05))
a.bone("heart", "body", CH - V(0, 0, .12)); HT = CH - V(0, 0, .12)
a.shape("heart", lambda p: smin(ell(p, HT + V(.05, .02, 0), (.30, .36, .28)), ell(p, HT + V(-.14, .16, .02), (.22, .24, .22)), .10) - .012 * np.sin(p[..., 1] * 30 + p[..., 0] * 17), HT - .6, HT + .6, .020, "heart")
a.shape("vein", lambda p: least(*[rope(p, [HT + V(*q) * .32, HT + V(*q) * .6 + V(0, .06, -.1), HT + V(*q) * 1.0 + V(0, .1, -.25)], [.07, .045, .035], .02, 4) for q in ((.7, .8, 0), (-.6, .9, .1), (.9, -.2, .1), (-.95, -.1, 0), (.1, -1, .1), (0, 1.1, 0))]), HT - 1.0, HT + 1.0, .022, "body")

# ---- legs: fur down to the knee, then bone, then ice ------------------------------------------------------------
FL = [(.52, 3.75, 1.05), (.60, 2.12, 1.22), (.62, .72, 1.02), (.62, .22, 1.20), (.62, 0., 1.34)]
HL = [(.44, 3.90, -1.60), (.62, 2.72, -1.25), (.60, 1.55, -2.08), (.60, .30, -1.78), (.60, 0., -1.62)]
def knuckle(p, x, y, r, r1): x, y = V(*x), V(*y); return smin(cap(p, at(x), at(y), r, r1), least(L(p - x - V(.07, 0, 0)) - r * 1.35, L(p - x + V(.07, 0, 0)) - r * 1.35, L(p - y - V(.06, 0, 0)) - r1 * 1.45, L(p - y + V(.06, 0, 0)) - r1 * 1.45), .06) - rough(p, .006, .5)
for n, P, r in (("fore", FL, .30), ("hind", HL, .36)):
    w = a.limbs([f"{n}{j}_" for j in range(3)] + [f"{n}_hoof_"], "body", P)
    a.shape("fur", lambda p, P=P, r=r: smax(cap(p, P[0], P[1], r, r * .52) - fur(turn_(p, .55, P[1][2], .3), p[..., 1] + .2 * p[..., 2], .15, .34, .055), P[1][1] - .02 + .10 * np.sin(p[..., 0] * 21) * np.sin(p[..., 2] * 19) - p[..., 1], .03), *around(P[:2], .55), .026, w, .4, True)
    a.shape("bone", lambda p, P=P: least(knuckle(p, P[1], P[2], .115, .095), knuckle(p, P[2], P[3], .095, .085)), *around(P[1:4], .3), .020, w, .35, True)
    a.shape("hoof", lambda p, P=P: least(*[smax(cap(p, (P[3][0] + s * .11, .28, P[3][2]), (P[3][0] + s * .13, .02, P[3][2] + .22), .115, .16), -p[..., 1], .02) for s in (-1, 1)]), *around(P[3:], .42), .020, w, .35, True)
    a.shape("sinew", lambda p, P=P: least(*[rope(p, [V(*P[1]) + V(x, .25, z), (V(*P[1]) + V(*P[2])) / 2 + V(x * 1.5, 0, z * 1.6), V(*P[2]) + V(x, .1, z)], [.05, .022, .035], .01, 4) for x, z in ((.10, -.12), (-.11, -.08), (.02, .15))]), *around(P[1:3], .35), .018, w, .35, True)
    m = a.faces(w, True)                            # ice that climbs its legs
    for k in range(13):
        t = k * 2.4; y = .05 + .12 * k; c = np.array([np.interp(y, [q[1] for q in P[::-1]], [q[i] for q in P[::-1]]) for i in range(3)]); d = V(np.sin(t), 0, np.cos(t)); h = (.62 - .030 * k) * (1 + .3 * np.sin(k * 5))
        crystal(m, ICE, [c + d * .02 - V(0, .10, 0), c + d * .15 + V(0, h * .42, 0), c + d * .24 + V(0, h, 0)], [.10, .085, .0], 5, k)

# ---- head: a skull with something still in its eyes ----------------------------------------------------------------
S0, S1 = HD + V(0, .10, .02), HD + V(0, -.54, 1.00)
def skull(p):
    q = sx(p); d = smin(ell(p, HD + V(0, .10, .12), (.35, .34, .40)), cap(p, HD + V(0, -.04, .42), S1, .25, .135), .14); d = smin(d, ell(p, S1 + V(0, .015, .02), (.150, .115, .17)), .05)
    d = smin(d, cap(q, HD + V(.20, .02, .45), HD + V(.25, -.20, .16), .075, .06), .05); d = smin(d, cap(q, HD + V(.13, .22, .42), HD + V(.30, .14, .30), .06, .05), .05)
    d = smax(d, -ell(q, HD + V(.28, .06, .36), (.155, .14, .15)), .02); d = smax(d, -ell(q, S1 + V(.075, .06, .10), (.050, .055, .16)), .02); return smax(d, -ell(q, HD + V(.24, -.30, .52), (.09, .10, .30)), .03) - rough(p, .005, .5)
HB = (HD + V(-.6, -1.1, -.5), HD + V(.6, .7, 1.8))
a.shape("bone", skull, *HB, .017, "head", .4)
a.shape("teeth", lambda p: least(*[cap(sx(p), S1 + V(.075 - .004 * k, -.02 + .045 * k, -.12 - .085 * k), S1 + V(.078 - .004 * k, -.11 + .040 * k, -.11 - .085 * k), .024, .016) for k in range(6)]), S1 - .8, S1 + .5, .012, "head")
JW = HD + V(0, -.30, .16)
a.shape("bone", lambda p: smin(least(cap(sx(p), JW + V(.17, .10, -.06), JW + V(.15, -.14, .16), .065, .06), cap(sx(p), JW + V(.15, -.14, .16), S1 + V(.03, -.17, -.14), .055, .042)), ell(p, S1 + V(0, -.17, -.12), (.075, .045, .11)), .04), HD + V(-.5, -1.2, -.3), HD + V(.5, .1, 1.7), .015, "jaw", .4)
a.shape("eye", lambda p: L(sx(p) - (HD + V(.265, .06, .37))) - .092, *HB, .012, "head"); a.shape("socket", lambda p: L(sx(p) - (HD + V(.20, .06, .33))) - .135, *HB, .018, "head")
EARC = HD + V(.28, .22, -.02)
for s, m_ in (("l", 1), ("r", -1)): a.bone("ear_" + s, "head", EARC * V(m_, 1, 1))
def ear(p): q = tilt(p, EARC, .25, 1.05); y = q[..., 1]; return smax(smax(np.abs(q[..., 0]) - .19 * np.sin(np.clip(y / .72, 0, 1) * np.pi) ** .7 - .02, np.abs(q[..., 2] + 1.1 * q[..., 0] ** 2) - .028, .02), np.abs(y - .36) - .36, .02)
a.shape("fur", lambda p: smax(ear(p), -least(L(tilt(p, EARC, .25, 1.05) - V(.16, .44, 0)) - .075, L(tilt(p, EARC, .25, 1.05) - V(-.14, .60, 0)) - .05), .01), EARC + V(-.4, -.3, -.5), EARC + V(1.0, .8, .5), .014, "ear_", both=True)
# icicles under jaw and mane
m = a.faces("head")
for k in range(7): c = S1 + V(.05 * np.sin(k * 3), -.02 + .05 * k, -.13 * k - .02); crystal(m, ("frost", "ice_c"), [c + V(0, -.1, 0), c + V(0, -.30 - .14 * abs(np.sin(k * 2.3)), 0)], [.040, 0], 5) if k % 2 == 0 else None
m = a.faces(flow)
for k in range(30):
    z = rng.uniform(-1.7, 1.9); x = rng.uniform(-.55, .55); y = next((y for y in np.linspace(2.4, 5.4, 160) if hide(V(x, y, z)[None])[0] < 0), None)
    if y is None or (z > 1.2 and abs(x) < .45): continue
    h = rng.uniform(.25, .80); crystal(m, ("frost", "ice_c"), [(x, y + .12, z), (x, y - h * .3, z), (x, y - h, z)], [.055, .045, 0], 5, k)

# ---- the ice: claws along its back, a breastplate over the hole, antlers --------------------------------------------------
m = a.faces(flow)
for k, z in enumerate(np.linspace(-1.9, 1.05, 11)):
    h = .65 + 1.35 * np.sin(np.clip((k + 1) / 12, 0, 1) * np.pi) * (1. if k % 2 else .62)
    for s in ((0,) if k % 2 else (-1, 1)):
        x = s * .34; y = 4.62 - abs(s) * .12; lean = -.55 * h; crystal(m, ICE, [(x, y - .25, z), (x + s * .10 * h, y + .35 * h, z + lean * .12), (x + s * .18 * h, y + .74 * h, z + lean * .48), (x + s * .20 * h, y + h, z + lean)], [.20, .19, .12, 0], 6, k)
for s in (-1, 1):
    for k in range(4): c = V(s * .72, 4.25 - .22 * k, .95 - .15 * k); crystal(m, ICE, [c - V(s * .1, 0, 0), c + V(s * .26, .16, -.10), c + V(s * (.52 - .06 * k), .48, -.32)], [.15, .12, 0], 5, k)
a.bone("plate", "body", CH); m = a.faces("plate")
for k in range(24):
    t = k * 2.399; r = .60 * np.sqrt((k + .5) / 24); c = CH + V(np.sin(t) * r * .86, np.cos(t) * r * 1.15, .30 - r * .55); d = unit(np.sin(t) * r, np.cos(t) * r * .7 + .25, 1.0); h = .50 + .25 * np.sin(k * 7.1) - .3 * r; crystal(m, ICE, [c - d * .28, c + d * h * .45, c + d * h], [.15, .135, 0], 6, k)
for s, m_ in (("l", 1), ("r", -1)): a.bone("ant_" + s, "head", HD + V(m_ * .17, .33, .10))
BEAM = [HD + V(*c) for c in ((.15, .28, .12), (.62, .85, -.18), (1.55, 1.35, -.42), (2.55, 1.95, -.38), (3.25, 2.95, -.05), (3.42, 4.05, .38), (3.12, 4.95, .75))]; BR = [.17, .19, .21, .20, .17, .11, 0.]
TINES = [(1, (.62, .75, 1.05), 1.35, .11), (2, (.12, 1.0, .35), 2.10, .15), (2, (.30, .45, 1.0), 1.25, .10), (3, (-.12, 1.0, .10), 2.35, .15), (3, (.85, .20, .75), 1.35, .10), (4, (-.55, 1.0, .10), 1.70, .13), (4, (1.0, .55, .10), 1.45, .11), (5, (-.75, .85, .30), 1.05, .08), (5, (.9, .8, .2), .85, .07)]
for asym in (1,):
    m = a.faces("ant_", True); crystal(m, ICE, BEAM, BR, 6)
    for b, d, l, r in TINES:
        d = unit(*d); c = BEAM[b]; bend = V(-.12, .20, .06) * l; mid = c + d * l * .55 + bend * .3; end = c + d * l + bend; crystal(m, ICE, [c, mid, end], [r, r * .85, 0], 5, b); s = np.cross(d, V(0, 0, 1)); crystal(m, ICE, [mid - d * .15, mid + unit(*(d + s * .9)) * l * .34], [r * .55, 0], 5, b)
    for k in range(9): c = BEAM[1 + k % 4] * (1 - k / 14) + BEAM[2 + k % 4] * (k / 14); d = unit(np.sin(k * 2.1), .5 + np.cos(k), np.cos(k * 3.3)); crystal(m, ICE, [c, c + d * .30, c + d * .48], [.10, .085, 0], 5, k)
# what the ice kept
def house(m, c, turn, lean, k, wall):
    with m.at(*c, turn=turn, lean=lean, roll=lean * .7, size=k):
        m.box(wall, -.5, .5, 0, .62, -.38, .38); m.slab(wall, [(-.5, .62), (0, .62), (.5, .62)], [(-.5, .63), (0, 1.10), (.5, .63)], -.38, .38)
        for s in (-1, 1): m.slab("snow", [(0, 1.10), (s * .62, .52)] if s > 0 else [(-.62, .52), (0, 1.10)], [(0, 1.24), (s * .64, .64)] if s > 0 else [(-.64, .64), (0, 1.24)], -.46, .46)
        for z in (-1, 1):
            for x in (-.26, .26): m.box("window", x - .10, x + .10, .24, .50, z * .385 - .01, z * .385 + .01); m.box("white", x - .13, x + .13, .20, .24, z * .39 - .02, z * .39 + .02); m.box("white", x - .13, x + .13, .50, .54, z * .39 - .02, z * .39 + .02)
            m.box("white", -.06, .06, 0, .34, z * .385 - .012, z * .385 + .012)
        for s in (-1, 1): m.box("window", s * .505 - .01, s * .505 + .01, .22, .48, -.12, .12)
        m.box("dark", .18, .32, .85, 1.32, -.10, .04)
m = a.faces("ant_l"); house(m, BEAM[3] + V(-.10, .16, .10), .5, .22, .62, "red"); house(m, BEAM[4] + V(-.72, .95, .05), -.7, -.25, .46, "ochre")
m = a.faces("ant_r"); f = lambda c: V(-c[0], c[1], c[2]); house(m, f(BEAM[2] + V(.25, .22, .10)), -.4, -.18, .55, "ochre")
with m.at(*f(BEAM[4] + V(-.35, .75, .10)), turn=.9, lean=.35, roll=.45, size=.80):   # a boat
    ring_ = lambda k, y, w: [(x * w * np.sin(np.clip((z + 1) / 2, 0, 1) * np.pi) ** .6, y + .16 * z * z, z * 1.0) for z in np.linspace(-1, 1, 11) for x in (k,)]
    for k in (-1, 1): m.grid("wood", [ring_(k, 0., .05), ring_(k, .22, .27), ring_(k, .46, .33)], flat=True); m.tube("white", ring_(k, .47, .33), .025, 4)
    m.tube("wood", [(0, .1, .1), (0, 1.55, .05)], .030, 5); m.tube("wood", [(-.5, 1.1, .05), (.5, 1.1, .05)], .018, 4); m.grid("sail", [[(x, 1.08 - y * .75, .05 + .22 * np.sin(y * np.pi)) for x in np.linspace(-.46, .46, 5)] for y in np.linspace(0, 1, 5)])
def flags(m, p, q, drop, n):
    P = [V(*p) + (V(*q) - V(*p)) * t - V(0, 4 * drop * t * (1 - t), 0) for t in np.linspace(0, 1, n + 1)]; m.tube("dark", P, .012, 4)
    for i, (x, y) in enumerate(zip(P, P[1:])): x, y = x + (y - x) * .15, x + (y - x) * .85; m.face(("red", "ochre", "blue")[i % 3], x, y, (x + y) / 2 - V(0, .22, 0)); m.face(("red", "ochre", "blue")[i % 3], y, x, (x + y) / 2 - V(0, .22, 0))
flags(a.faces("head"), BEAM[2] + V(.1, 1.0, 0), f(BEAM[2] + V(.1, 1.1, 0)), .75, 15); flags(a.faces("ant_l"), BEAM[3] + V(0, 1.6, 0), BEAM[5] + V(-.4, .2, 0), .35, 8); flags(a.faces("ant_r"), f(BEAM[2] + V(.3, .1, 0)), f(BEAM[5]), .7, 12)

# ---- open: the heads it had and will have, a ring of the same moment, the ten lights ------------------------------------------
for s, m_ in (("a", 1), ("b", -1)):
    a.bone("past_" + s, "body", NK)
    a.shape("ghost", lambda p: smin(skull(p), smax(cap(p, NK + V(0, .1, .1), HD, .42, .26) - mane(p) * .8, .2 - p[..., 2] + .8, .1), .08), (-.9, 4.2, .9), (.9, 6.7, 4.4), .030, "past_" + s, .25)
    m = a.faces("past_" + s)
    for q in (at, flip): crystal(m, ("ghost",), [V(*q(c)) for c in BEAM], [r * .55 for r in BR], 4); [crystal(m, ("ghost",), [V(*q(BEAM[b])), V(*q(BEAM[b] + unit(*d) * l + V(-.12, .20, .06) * l))], [r * .5, 0], 4) for b, d, l, r in TINES[:7]]
    a.shape("ghost_eye", lambda p: L(sx(p) - (HD + V(.25, .045, .36))) - .085, *HB, .018, "past_" + s)
a.bone("dial", "body", (0, 4.6, -.6)); m = a.faces("dial"); DC = V(0, 4.6, -.6)
for r, w in ((2.9, .035), (3.35, .060)): m.tube("ring", [DC + V(r * np.sin(t), r * np.cos(t), 0) for t in np.linspace(0, 2 * np.pi, 61)], w, 5)
for i in range(12): t = i * np.pi / 6; d = V(np.sin(t), np.cos(t), 0); crystal(m, ICE, [DC + d * 2.95, DC + d * 3.35, DC + d * (4.3 if i % 3 == 0 else 3.8)], [.05, .13, 0], 4)
a.bone("halo", "body", (0, 5.2, -1.4)); halo(a.faces("halo"), (0, 5.2, -1.4), 2.6, 7)
a.write()

"""Dresses the masked raiders of the wild. Each of them loves one monster and has built its costume from scrap:

stag    Candelhart:  a give-way sign for a face, antlers of copper pipe with light bulbs, a theatre curtain for a cape; swings a parking meter.
peacock Lamperon:    a hubcap and a traffic cone for a head, a tail of umbrella cloth with old CDs for eyes; fights with a furled umbrella.
moth    Filamoth:    a scooter helmet with swimming goggles, wings of kite cloth edged with party lights; fights with a carpet beater.
They share the hero's body, like the soldiers. The first letters of a part say what carries it: h_ head, b_ back and chest, l_ legs, p_ hips; the rest bends with the body.
Usage: python tools/sculpt/raiders.py [stag] [peacock] [moth] [tools]
"""
import soldiers as S
from soldiers import *
from seaside import rope
least = lambda *a: np.minimum.reduce(a)
rot = lambda u, v, a: (u * np.cos(a) + v * np.sin(a), v * np.cos(a) - u * np.sin(a))
flat3 = lambda u, v, w: np.stack([u, v, w], -1)
# ---- clothes they all wear in their own colours ----------------------------------------
sweater = lambda p: jacket(p, .90) + .0016 * np.sin(Y(p) * 260)
rib = lambda p: smax(S.layer(p, .019, .0070), least(np.abs(Y(p) - .915) - .028 + 9 * (np.abs(X(p)) > .26), np.abs(np.abs(X(p)) - .565) - .028), .004)
def bands(p, ys, w, xs=()): return smax(S.layer(p, .0175, .0062), least(far(p), *[np.abs(Y(p) - y) - w + 9 * (np.abs(X(p)) > .19) for y in ys], *[np.abs(np.abs(X(p)) - x) - w for x in xs]), .002)
def patch(p, c, s, turn, back=False):                # a square of other cloth, c = (x, y)
    u, v = rot(X(p) - c[0], Y(p) - c[1], turn); return np.maximum(np.maximum(S.layer(p, .0185, .0062), np.maximum(np.abs(u), np.abs(v)) - s), Z(p) if not back else -Z(p))
def stitch(p, c, s, turn, back=False):
    u, v = rot(X(p) - c[0], Y(p) - c[1], turn); m = np.maximum(np.abs(u), np.abs(v)); run = np.where(np.abs(u) > np.abs(v), v, u); return np.maximum(np.maximum(S.layer(p, .021, .0066), np.maximum(np.abs(m - s) - .010, np.abs((run / .022) % 1 - .5) * .022 - .0036)), Z(p) if not back else -Z(p))
def scarf(p):                                        # wound round the neck, one end over the shoulder
    a = np.arctan2(X(p), -Z(p)); d = far(p)
    for k, (y, r) in enumerate(((1.468, .104), (1.500, .094))): d = np.minimum(d, np.hypot(np.hypot(X(p), Z(p) - .004) - r, (Y(p) - y - .010 * np.sin(a + k * 2)) * .85) - .026 - .003 * np.sin(a * 14 + Y(p) * 60))
    return d
warmer = lambda p, y0=.13, y1=.42: smax(np.abs(people.shaft(p) - people.calf(np.clip(Y(p), .13, .385)) - .010 - .006 * np.sin(Y(p) * 95)) - .009, np.maximum(y0 - Y(p), Y(p) - y1), .006)
pair = lambda f, h=.0060, lo=.05, hi=.46: {k: note(lambda g=g, b=b: thin(g, sculpt.mesh(g, *b, h), .22)) for k, g, b in (("r", f, ((-.06, lo, -.09), (.18, hi, .18))), ("l", lambda p: f(p * V(-1, 1, 1)), ((-.18, lo, -.09), (.06, hi, .18))))}
def legs(name, f, **k): return {f"boot_{s}{name}": i for s, i in pair(f, **k).items()}
stripes = lambda p, n=.075: np.maximum(warmer(p) - .0055, np.abs((Y(p) / n) % 1 - .5) * n - n * .24)
# ---- the stag -----------------------------------------------------------------------------
sign_z = lambda p: Z(p) + .170 - 1.5 * X(p) ** 2 - .10 * (Y(p) - 1.62)
def giveway(p, grow=0.):                              # a triangle standing on its tip, with round corners
    x, y = np.abs(X(p)), Y(p) - 1.625; return np.maximum(y - .092, x * .885 - y * -.0 + (-y) * .466 - .0745) - .022 - grow
def sign_(p): return np.maximum(giveway(p), np.abs(sign_z(p)) - .0050)
sign_red = lambda p: np.maximum(np.maximum(giveway(p, .001), -giveway(p, -.027)), np.abs(sign_z(p)) - .0075)
def reflect(p, r, t): return np.maximum(np.hypot((np.abs(X(p)) - .058) * 1.0, Y(p) - 1.655) - r, np.abs(sign_z(p) + .010) - t)
stag_rim = lambda p: np.maximum(reflect(p, .034, .013), .025 - np.hypot(np.abs(X(p)) - .058, Y(p) - 1.655)); stag_eye = lambda p: reflect(p, .027, .013); stag_lid = lambda p: (lambda x, y: np.maximum(np.abs(y - 1.690 - .30 * (x - .058)) - .009, np.maximum(np.abs(x - .058) - .042, np.abs(sign_z(p) + .014) - .010)))(np.abs(X(p)), Y(p))
stag_nose = lambda p: smax(ell(p, (0, 1.530, -.178), (.030, .024, .026)), -Z(p) - .21, .004); stag_grin = lambda p: np.maximum(np.abs(sign_z(p)) - .0085, least(np.maximum(np.abs(np.abs(np.hypot(np.abs(X(p)) - .020, Y(p) - 1.512)) - .017) - .0032, Y(p) - 1.511), *[np.hypot(np.abs(X(p)) - .072 - .016 * i, Y(p) - 1.603 - .012 * (i % 2)) - .0045 for i in range(2)]))
def stag_ear(p, s=1.):                               # soles of old shoes
    u, v = rot(np.abs(X(p)) - .155, Y(p) - 1.700, .30); return np.maximum(np.hypot(u / 1.0, v * (2.0 + 5 * u)) - .062 * s, np.abs(Z(p) + .055 - .3 * (np.abs(X(p)) - .1)) - .012 - (0 if s == 1 else .003))
PIPE = [[(.055, 1.740, -.02), (.085, 1.830, -.01), (.165, 1.890, .0), (.235, 1.905, .0), (.270, 1.985, -.01), (.265, 2.085, -.02)], [(.150, 1.885, 0), (.150, 1.970, -.05), (.155, 2.040, -.06)], [(.235, 1.905, 0), (.320, 1.900, -.04), (.345, 1.965, -.05)], [(.085, 1.830, -.01), (.080, 1.900, -.09), (.085, 1.950, -.11)]]
def antler(p): q = sx(p); return least(*[cap(q, a, b, .0135, .0130) for l in PIPE for a, b in zip(l, l[1:])])
antler_joint = lambda p: (lambda q: least(*[L(q - V(*a)) - .0215 for l in PIPE for a in l[:-1]], *[np.maximum(np.hypot(X(q) - l[-1][0], Z(q) - l[-1][2]) - .019, np.abs(Y(q) - l[-1][1] - .008) - .018) for l in PIPE]))(sx(p)); bulbs = lambda p: (lambda q: least(*[smin(L(q - V(l[-1][0], l[-1][1] + .058, l[-1][2])) - .031, cap(q, (l[-1][0], l[-1][1] + .02, l[-1][2]), (l[-1][0], l[-1][1] + .045, l[-1][2]), .014, .018), .012) for l in PIPE]))(sx(p))
HANG = [((.190, 1.893, 0), .075), ((.122, 1.862, 0), .060), ((.300, 1.900, -.03), .085)]
strings_ = lambda p: (lambda q: least(*[cap(q, c, (c[0], c[1] - l, c[2]), .0028, .0028) for c, l in HANG]))(sx(p)); keys = lambda p: (lambda q: least(*[least(np.hypot(np.abs(np.hypot(X(q) - c[0], Y(q) - c[1] + l + .013) - .012), Z(q) - c[2]) - .0045, box(q, (c[0], c[1] - l - .050, c[2]), (.0040, .026, .0035), .001), box(q, (c[0] + .009, c[1] - l - .066, c[2]), (.008, .0045, .0035), .001)) for c, l in HANG]))(sx(p))
# the cape: a theatre curtain with its gold fringe still on
def fold(p): a = np.arctan2(X(p), -Z(p)); return a, np.clip((1.44 - Y(p)) / .75, 0, 1)
def cape_e(p): a, t = fold(p); f = 1 + (.03 + .07 * t) * np.sin(a * 11 + 1.2 * np.sin(a * 2)); return np.hypot(X(p) / ((.128 + .175 * np.clip(t * 3.2, 0, 1) ** .55 + .055 * t) * f), (Z(p) - .02) / ((.110 + .080 * np.clip(t * 2.2, 0, 1) ** .7 + .11 * t) * f))
def cape(p, t=.007): a, k = fold(p); e = (cape_e(p) - 1) * .20; hem = .765 + .012 * np.sin(a * 11); return smax(smax(np.abs(e) - t, np.maximum(hem - Y(p), Y(p) - 1.462), .005), (1.12 - np.abs(a)) * .16, .005)
cape_gold = lambda p: (lambda a: smax(np.abs((cape_e(p) - 1) * .20) - .0115, np.maximum(least(np.abs(Y(p) - .800 - .012 * np.sin(a * 11)) - .010, np.maximum(np.abs(((a / .085) % 1 - .5)) * .085 * .26 - .0065, np.abs(Y(p) - .765 - .012 * np.sin(a * 11)) - .030)), (1.11 - np.abs(a)) * .16), .002))(fold(p)[0])
cape_rope = lambda p: least(rope(p, [(-.150, 1.395, -.128), (-.07, 1.345, -.165), (.03, 1.335, -.165), (.150, 1.395, -.128)], [.011, .011], .01, 6), *[least(L(p - V(x, 1.330 - d, -.170)) - .017, np.maximum(np.hypot(X(p) - x, Z(p) + .170) - .012 - .12 * np.clip(1.310 - d - Y(p), 0, .1), np.maximum(Y(p) - 1.322 + d, 1.250 - d - Y(p)))) for x, d in ((-.012, .02), (.028, .0))])
anklets = lambda p: least(*[np.hypot(people.shaft(p) - people.calf(np.clip(y, .13, .385)) - .012, Y(p) - y) - .009 for y in (.385, .35, .315)])
# ---- the peacock ------------------------------------------------------------------------------
dome_ = lambda p: ell(p, (0, 1.640, -.004), (.128, .138, .134)); hubcap = lambda p: smax(smax(dome_(p), -(dome_(p) + .012), .003), 1.555 + .35 * np.clip(Z(p) + .02, 0, 1) - Y(p), .004) + .0035 * (np.abs((np.arctan2(X(p), Z(p)) / .26) % 1 - .5) > .43) * (Y(p) > 1.66)
def cone_(p): c, d = V(0, 1.612, -.115), V(0, -.22, -1) / L(V(0, -.22, -1)); q = p - c; t = q @ d; r = L(q - t[..., None] * d); return smax(r - .050 + .30 * t, np.maximum(-t, t - .135), .006), t
beak = lambda p: cone_(p)[0]; beak_band = lambda p: np.maximum(cone_(p)[0] - .0030, np.abs(cone_(p)[1] - .062) - .013)
def lid(p, r, t): q = sx(p) - V(.066, 1.668, -.112); n = V(.42, .10, -.90) / L(V(.42, .10, -.90)); h = q @ n; return np.maximum(L(q - h[..., None] * n) - r, np.abs(h - .008) - t)
pea_eye = lambda p: lid(p, .036, .010); pea_ring = lambda p: np.maximum(lid(p, .041, .012), -lid(p, .034, .03)); pea_pupil = lambda p: lid(p, .017, .0145)
pea_brow = lambda p: (lambda x: np.maximum(np.abs(Y(p) - 1.708 - .25 * (x - .066)) - .008, np.maximum(np.abs(x - .066) - .040, np.abs(dome_(p) - .012) - .012)))(np.abs(X(p))) + 9 * (Z(p) > 0)
lampc = V(0, 1.850, -.004); pea_lamp = lambda p: (lambda q: least(np.maximum(np.hypot(X(q), Z(q)) - .046, np.abs(Y(q) + .055) - .014), np.maximum(np.hypot(X(q), Z(q)) - .052 + .55 * np.clip(Y(q) - .05, 0, 1), np.abs(Y(q) - .072) - .026), cap(q, (0, -.09, 0), (0, -.06, 0), .03, .03), *[cap(q, (.042 * np.cos(a), -.05, .042 * np.sin(a)), (.042 * np.cos(a), .05, .042 * np.sin(a)), .0045, .0045) for a in (.78, 2.35, 3.93, 5.5)], np.hypot(np.hypot(X(q), Y(q) - .108) - .020, Z(q)) - .0045))(p - lampc); pea_fire = lambda p: ell(p - lampc, (0, 0, 0), (.028, .040, .028))
FAN = [(a, .84 if i % 2 == 0 else .72) for i, a in enumerate(np.linspace(-1.62, 1.62, 9))]
def feather(p, i, grow=0., thick=.006):               # umbrella cloth on a rib, fanned out behind the back
    a, l = FAN[i]; u, v = rot(Y(p) - 1.10, X(p), a); w = Z(p) - .185 - .012 * (i % 2) - .16 * np.clip(u, 0, 1) ** 1.3; s = np.clip(u / l, 0, 1); half = .165 * np.sin(np.pi * np.clip(s * .92 + .04, 0, 1) ** 1.25) ** .8 + .012; return np.maximum(np.maximum((np.abs(v) - half) * .8, np.maximum(-u + .02, u - l)) - grow, np.abs(w + .35 * v ** 2 * 3) - thick), u, v, w, l
def feathers(k): return lambda p: least(*[feather(p, i)[0] for i in range(9) if i % 3 == k])
def chevron(p):
    d = far(p)
    for i in range(9): f, u, v, w, l = feather(p, i, 0., .0085); d = np.minimum(d, np.maximum(f, np.abs(u - l * .42 + np.abs(v) * .8) - .028))
    return d
def ribs(p):
    d = far(p)
    for i in range(9): f, u, v, w, l = feather(p, i, .004, .009); g = feather(p, i, -.008, .02)[0]; d = least(d, np.maximum(f, -g), np.maximum(np.hypot(v, w - .008) - .0055, np.maximum(-u, u - l - .02)))
    return d
def disc(p, r0, r1, t):
    d = far(p)
    for i in range(9): f, u, v, w, l = feather(p, i); k = np.hypot(u - l * .74, v); d = np.minimum(d, np.maximum(np.maximum(k - r1, r0 - k), np.abs(w) - t))
    return d
bib = lambda p: (lambda x, y: np.maximum(np.maximum(S.layer(p, .024 + .006 * np.sin(y * 70), .010), Z(p)), np.maximum(x - .088 + .10 * np.clip(1.40 - y, 0, 1), 1.115 + .9 * x + .018 * np.abs(np.sin(X(p) * 80)) - y)))(np.abs(X(p)), Y(p))
KILT = (1.0, .60, (.165, .140), (.255, .232)); kilt = lambda p: shell(p, *KILT, 12, .05, .0070)[0]
def kilt_bits(k): return lambda p: (lambda r: np.maximum(np.abs(r[1]) - .0105, np.maximum(np.abs(((r[2] * 6 / np.pi + k * .5 + .25) % 1) - .5) * .09 - .012, np.maximum(.625 + .03 * k - Y(p), Y(p) - .93))))(shell(p, *KILT, 12, .05, .0070))
sash_ = lambda p: S.belt_(p, .985, .030)
# ---- the moth ------------------------------------------------------------------------------------
hel = lambda p: ell(p, (0, 1.655, .004), (.140, .146, .150)); shellm = lambda p: smax(smax(hel(p), -(hel(p) + .016), .003), np.maximum(1.545 - Y(p), np.where(Z(p) < -.02, -np.maximum(np.abs(X(p)) - .108, np.abs(Y(p) - 1.612) - .058), -9.)), .006); wrap = lambda p: smax(np.abs(ell(p, (0, 1.628, -.004), (.116, .134, .124))) - .008, np.maximum(1.47 - Y(p), Y(p) - 1.72), .004) + .0022 * np.sin(Y(p) * 170 + X(p) * 20)
def gog(p, r0, r1, t0, t1): q = sx(p) - V(.056, 1.622, -.118); n = V(.30, .04, -.95) / L(V(.30, .04, -.95)); h = q @ n; r = L((q - h[..., None] * n) * V(1, .92, 1)); return np.maximum(np.maximum(r - r1, r0 - r), np.maximum(-h + t0, h - t1))
gog_rim = lambda p: least(gog(p, .037, .049, -.02, .022), cap(p, (-.015, 1.625, -.145), (.015, 1.625, -.145), .009, .009)); gog_glass = lambda p: gog(p, -1, .040, -.004, .013); gog_glint = lambda p: least(*[(lambda c: L(p - V(*c)) - .010)((s * .056 + .013, 1.640, -.139)) for s in (-1, 1)]); gog_pupil = lambda p: gog(p, -1, .019, .010, .0165)
stick = lambda p: least(np.maximum(hel(p) - .003, np.maximum(np.maximum(np.abs(X(p)) - .012, 1.73 - Y(p)), -hel(p) - .004)), np.maximum(np.abs(hel(p)) - .004, np.maximum(least(*[np.abs(np.hypot(Z(p) - .03, Y(p) - 1.67) - r) - .006 for r in (.028, .055)]), .08 - np.abs(X(p)))))
curl = lambda p: (lambda q: rope(q, [(.050, 1.785, -.03), (.090, 1.880, -.05), (.150, 1.960, -.06), (.215, 1.975, -.06), (.240, 1.925, -.06), (.205, 1.895, -.06), (.185, 1.925, -.06)], [.0095, .0085], .003, 8))(sx(p))
def boa(p): a = np.arctan2(X(p), -Z(p)); r = np.hypot(np.hypot(X(p), Z(p) - .006) - .118 - .02 * np.cos(a) * 0, Y(p) - 1.468 + .018 * np.cos(a)); return (r - .046 - .014 * np.abs(np.sin(a * 9 + Y(p) * 60)) * np.abs(np.sin(Y(p) * 75 + a * 3))) * .7
def wing(p, k, grow=0., t=.006):                      # k 0: the big one, 1: the small one below
    q = np.stack([np.abs(X(p)), Y(p), Z(p)], -1); c, a, l, h = ((.400, 1.445, 0), .42, .345, .175) if k == 0 else ((.325, 1.045, 0), -.50, .240, .150); u, v = rot(X(q) - c[0], Y(q) - c[1], a); w = Z(q) - .150 - .30 * (X(q) - .04) * .55; wide = h * (1 + .30 * u / l); e = (np.hypot(u / l, v / wide) - 1) * h * .75 + .010 * np.cos(np.arctan2(v / h, u / l) * 9); return np.maximum(e - grow, np.abs(w) - t), u, v, w, e
wings = lambda p: least(wing(p, 0)[0], wing(p, 1)[0]); wing_edge = lambda p: least(*[(lambda r: np.hypot(r[4], r[3]) - .0135)(wing(p, k)) for k in (0, 1)])
def wing_ink(p):
    d = far(p)
    for k in (0, 1): f, u, v, w, e = wing(p, k, 0., .0095); d = np.minimum(d, np.maximum(f, np.abs(e + .036) - .0065))
    f, u, v, w, e = wing(p, 0, 0., .0095); a = np.arctan2(v, u - .08); r = np.hypot(u - .08, v); return np.minimum(d, np.maximum(f, np.abs(r - .050 - .022 * np.cos(a * 5)) - .0065))
def wing_dots(p): f, u, v, w, e = wing(p, 1, 0., .0095); g, a, b, _, _ = wing(p, 0, 0., .0095); return least(np.maximum(f, least(np.abs(np.hypot(u - .03, v) - .050) - .010, np.hypot(u + .10, v) - .022)), np.maximum(g, np.maximum(least(*[np.abs(b - k * (a + .34)) - .0065 for k in (-.22, 0, .22)]), np.abs(a + .16) - .085)))
wing_bone = lambda p: (lambda q: least(cap(q, (.03, 1.24, .150), (.62, 1.52, .245), .009, .006), cap(q, (.03, 1.20, .150), (.47, .93, .220), .009, .006)))(np.stack([np.abs(X(p)), Y(p), Z(p)], -1)); pack = lambda p: least(box(p, (0, 1.22, .165), (.075, .110, .035), .02), smax(smax(S.layer(p, .023, .0050), np.abs(np.abs(X(p)) - .095) - .013, .003), 1.10 - Y(p), .004))
MK = (1.0, .66, (.166, .142), (.290, .268)); tutu = lambda p: shell(p, *MK, 16, .09, .0070)[0]; tutu_line = lambda p: (lambda r: np.maximum(np.abs(r[1]) - .0110, least(np.abs(Y(p) - .690 - .012 * np.sin(r[2] * 16)) - .009, np.abs(Y(p) - .735 - .012 * np.sin(r[2] * 16)) - .006)))(shell(p, *MK, 16, .09, .0070))
CABLE = [(.03, .985, .165), (.06, .80, .26), (.02, .62, .33), (-.06, .50, .36), (-.10, .56, .41), (-.05, .62, .44)]; cable = lambda p: rope(p, CABLE, [.013, .013], .004, 7); plug = lambda p: least(box(p, (-.040, .640, .447), (.026, .030, .020), .008), *[cap(p, (-.040 + s, .665, .447), (-.040 + s, .710, .447), .0045, .0045) for s in (-.012, .012)])
# ---- what they fight with; measured on Rook's hand, like the soldiers' tools ---------------------------
meter_pole = lambda p: (lambda x, y, z: least(cap(flat3(x, y, z), (0, 0, .30), (0, 0, -.66), .0185, .0185), np.maximum(np.hypot(x, y) - .030, np.abs(z + .64) - .030)))(*w(p))
def meter(p): x, y, z = w(p); q = flat3(x, y, z); return smin(box(q, (0, 0, -.775), (.080, .056, .100), .025), smax(np.hypot(x, z + .875) - .080, np.abs(y) - .056, .02), .015)
meter_glass = lambda p: (lambda x, y, z: np.maximum(np.maximum(np.hypot(x, z + .885) - .058, z + .872), np.abs(y) - .064))(*w(p)); meter_red = lambda p: (lambda x, y, z: least(np.maximum(np.abs(x * .9 + (z + .90) * .3) - .006, np.maximum(np.abs(z + .905) - .030, np.abs(y) - .067)), np.maximum(np.abs(np.abs(z + .745) - .020) - .008, np.maximum(np.abs(x) - .045, np.abs(y) - .062))))(*w(p))
meter_lump = lambda p: (lambda x, y, z: ell(flat3(x, y, z), (0, 0, .33), (.070, .062, .060)) + .007 * np.sin(x * 47 + 1) * np.sin(y * 39) * np.sin(z * 43) - .004 * np.sin(x * 90) * np.sin(z * 80))(*w(p)); meter_tape = lambda p: (lambda x, y, z: np.maximum(np.hypot(x, y) - .0225 - .002 * np.sin(z * 210), np.abs(z) - .10))(*w(p))
def brolly(p): x, y, z = w(p); r = np.hypot(x, y); a = np.arctan2(y, x); f = np.interp(z, [-1.02, -.90, -.50, -.26, -.20], [.012, .024, .058, .066, .030]).astype(np.float32); return smax(r - f * (1 + .16 * np.sin(a * 8 + z * 16)), np.maximum(-1.02 - z, z + .20), .006) * .8
brolly_stripe = lambda p: (lambda x, y, z: np.maximum(brolly(p) - .0028, np.abs(((z + .02 * np.arctan2(y, x)) / .19) % 1 - .5) * .19 - .045))(*w(p)); brolly_iron = lambda p: (lambda x, y, z: least(cap(flat3(x, y, z), (0, 0, -.22), (0, 0, .16), .0105, .0105), cap(flat3(x, y, z), (0, 0, -1.0), (0, 0, -1.17), .012, .004), np.hypot(np.hypot(x, y) - .058, z + .335) - .008))(*w(p)); brolly_hook = lambda p: (lambda x, y, z: least(cap(flat3(x, y, z), (0, 0, -.05), (0, 0, .20), .0165, .0165), np.maximum(np.hypot(np.hypot(x - .055, z - .20) - .055, y) - .0165, .20 - z), L(flat3(x - .11, y, z - .195)) - .018))(*w(p))
def beater(p):
    x, y, z = w(p); ring_ = lambda cx, cz, a, b: np.hypot((np.hypot((x - cx) / a, (z - cz) / b) - 1) * min(a, b), y - .006 * np.sin(np.arctan2(x - cx, z - cz) * 6)) - .0115; return least(cap(flat3(x, y, z), (0, 0, .24), (0, 0, -.42), .0165, .0150) - .0016 * np.sin(z * 150), ring_(0, -.66, .185, .235), ring_(0, -.66, .165, .215), ring_(-.075, -.60, .085, .110), ring_(.075, -.60, .085, .110), ring_(0, -.745, .085, .105))
beater_tie = lambda p: (lambda x, y, z: least(np.maximum(np.hypot(x, y) - .024 - .003 * np.sin(z * 230), np.abs(z + .425) - .045), np.maximum(np.hypot(x, y) - .0215, np.abs(z - .20) - .03), *[box(flat3(*rot(x, z + .40, s * .5), y)[..., [0, 2, 1]], (s * .012, 0, .075), (.012, .004, .065), .002) for s in (-1, 1)]))(*w(p))

HOLD = {"h": "mask", "b": "collar", "l": "skirt", "p": "satchel"}
def main(names):
    j, blob, _ = read_vrm(OUT / "hero_body.glb"); B = bones(j); body = Body(OUT / "hero_body.glb"); base = weigher(B, body); files = []; write = lambda who, parts: files.append((OUT / f"{who}_gear.glb", "Gear", parts, B, lambda n, v: base(HOLD[n[0]] if n[1:2] == "_" else n[:6] if n.startswith("boot_") else n, v)))
    dressed = body.only((body.p[:, 1] > .84) & (body.weight("Hand", "Neck", "Head", "Thumb", "Index", "Middle", "Ring", "Little") < .6)); S.SKIN = dressed.skin((-.64, .86, -.22), (.64, 1.52, .22), fill=.05, h=.0075, soft=2.2)
    A = ((-.62, .86, -.24), (.62, 1.53, .22)); T = ((-.26, .86, -.24), (.26, 1.53, .22)); H = ((-.14, 1.43, -.17), (.14, 1.78, .14)); K = ((-.34, .55, -.32), (.34, 1.03, .32)); R = ((-.21, 1.40, -.24), (.21, 1.82, .06)); N = ((-.46, 1.70, -.18), (.46, 2.20, .06))
    coat = {"jacket": mesh(sweater, *A, .0058, .25), "rib": mesh(rib, *A, .0050, .25), "h_hood": mesh(hood, *H, .0055)}
    if "stag" in names:
        PA = [((-.115, 1.13), .050, .2, False), ((.09, 1.05), .040, -.3, False)]
        write("stag", coat | {"h_sign": mesh(sign_, *R, .0032, .25), "h_red": mesh(sign_red, *R, .0030, .25), "h_rim": mesh(stag_rim, *R, .0030, .35), "h_eye": mesh(stag_eye, *R, .0034), "h_lid": mesh(stag_lid, *R, .0030), "h_nose": mesh(stag_nose, *R, .0034), "h_ink": mesh(stag_grin, *R, .0022, .4), "h_ear": mesh(stag_ear, (-.24, 1.62, -.10), (.24, 1.80, .01), .0036), "h_ear2": mesh(lambda p: stag_ear(p, .66), (-.24, 1.62, -.10), (.24, 1.80, .01), .0034),
            "h_pipe": mesh(antler, *N, .0046), "h_joint": mesh(antler_joint, *N, .0040), "h_bulb": mesh(bulbs, *N, .0044), "h_string": mesh(strings_, *N, .0026, .4), "h_key": mesh(keys, *N, .0026, .4), "b_cape": mesh(cape, (-.42, .72, -.30), (.42, 1.49, .36), .0068, .25), "b_gold": mesh(cape_gold, (-.42, .72, -.30), (.42, .84, .36), .0040, .35), "b_rope": mesh(cape_rope, (-.19, 1.20, -.22), (.19, 1.43, -.08), .0040),
            "patch": note(lambda: thin(lambda p: least(*[patch(p, *a) for a in PA]), sculpt.mesh(lambda p: least(*[patch(p, *a) for a in PA]), *T, .0045), .3)), "stitch": note(lambda: thin(lambda p: least(*[stitch(p, *a) for a in PA]), sculpt.mesh(lambda p: least(*[stitch(p, *a) for a in PA]), *T, .0036), .4)), "belt": mesh(S.belt_, *T, .0045), "buckle": mesh(S.buckle_, *T, .0036)} | legs("", people.boot) | legs("_gold", anklets, h=.0045))
    if "peacock" in names:
        G = ((-1.02, .78, .12), (1.02, 2.0, .42)); E = ((-.16, 1.50, -.28), (.16, 1.80, .15))
        write("peacock", coat | {"h_dome": mesh(hubcap, *E, .0042, .25), "h_beak": mesh(beak, *E, .0038), "h_band": mesh(beak_band, *E, .0030, .35), "h_eye": mesh(pea_eye, *E, .0032), "h_ring": mesh(pea_ring, *E, .0028, .4), "h_pupil": mesh(pea_pupil, *E, .0030), "h_brow": mesh(pea_brow, *E, .0030), "h_lamp": mesh(pea_lamp, (-.08, 1.74, -.08), (.08, 1.99, .08), .0032), "h_fire": mesh(pea_fire, (-.05, 1.79, -.05), (.05, 1.91, .05), .0040), "h_scarf": mesh(scarf, (-.15, 1.42, -.15), (.15, 1.55, .15), .0045),
            **{f"b_fan{k}": mesh(feathers(k), *G, .0058, .22) for k in range(3)}, "b_chevron": mesh(chevron, *G, .0052, .25), "b_rib": mesh(ribs, *G, .0050, .3), "b_disc": mesh(lambda p: disc(p, .020, .078, .011), *G, .0046, .25), "b_shine": mesh(lambda p: disc(p, .036, .050, .0135), *G, .0042, .3), "bib": mesh(bib, *T, .0050), "l_kilt": mesh(kilt, *K, .0065), "l_bit0": mesh(kilt_bits(0), *K, .0050), "l_bit1": mesh(kilt_bits(1), *K, .0050), "belt": mesh(sash_, *T, .0045), "stripe": mesh(lambda p: bands(p, (), .020, (.30, .38, .46)), *A, .0050)} | legs("", warmer) | legs("_stripe", stripes, h=.0050))
    if "moth" in names:
        G = ((-.80, .74, .10), (.80, 1.78, .34)); E = ((-.17, 1.45, -.20), (.17, 1.82, .17))
        write("moth", coat | {"h_shell": mesh(shellm, *E, .0045, .25), "h_wrap": mesh(wrap, *E, .0050, .25), "h_rim": mesh(gog_rim, *E, .0032), "h_glass": mesh(gog_glass, *E, .0036), "h_pupil": mesh(gog_pupil, *E, .0030), "h_glint": mesh(gog_glint, *E, .0030), "h_stick": mesh(stick, *E, .0036), "h_curl": mesh(curl, (-.28, 1.76, -.10), (.28, 2.01, .0), .0036), "b_boa": mesh(boa, (-.21, 1.38, -.20), (.21, 1.56, .21), .0050),
            "b_wing": mesh(wings, *G, .0058, .2), "b_edge": mesh(wing_edge, *G, .0055, .25), "b_ink": mesh(wing_ink, *G, .0048, .3), "b_dots": mesh(wing_dots, *G, .0048, .3), "b_bone": mesh(wing_bone, *G, .0050), "b_pack": mesh(pack, *T, .0048), "l_tutu": mesh(tutu, *K, .0060), "l_line": mesh(tutu_line, *K, .0050), "belt": mesh(S.belt_, *T, .0045), "stripe": mesh(lambda p: bands(p, (1.10, 1.16), .012, (.33, .42)), *A, .0048), "p_cable": mesh(cable, (-.14, .46, .13), (.10, 1.02, .47), .0044), "p_plug": mesh(plug, (-.09, .58, .41), (.01, .73, .49), .0032)} | legs("", warmer) | legs("_stripe", lambda p: stripes(p, .10), h=.0050))
    if "tools" in names:
        from wardrobe import WEAR, wear
        M = ((.60, 1.43, -1.0), (.82, 1.60, .43)); U = ((.60, 1.43, -1.2), (.86, 1.60, .30)); Q = ((.48, 1.46, -.93), (.94, 1.565, .29))
        files.append((OUT / "raider_tools.glb", "Tools", {"meter": mesh(meter, *M, .0046), "meter_pole": mesh(meter_pole, *M, .0044), "meter_glass": mesh(meter_glass, *M, .0036), "meter_red": mesh(meter_red, *M, .0032, .4), "meter_lump": mesh(meter_lump, *M, .0050), "meter_tape": mesh(meter_tape, *M, .0036), "brolly": mesh(brolly, *U, .0042), "brolly_stripe": mesh(brolly_stripe, *U, .0038), "brolly_iron": mesh(brolly_iron, *U, .0036), "brolly_hook": mesh(brolly_hook, *U, .0040), "beater": mesh(beater, *Q, .0042), "beater_tie": mesh(beater_tie, *Q, .0034)}, WEAR, wear))
    import multiprocessing as mp
    with mp.get_context("fork").Pool(4) as pool: done = pool.map(run, range(len(JOBS)), 1)
    for path, name, parts, rig, how in files:
        empty = [k for k, i in parts.items() if not len(done[i][2])]; assert not empty, (path.name, empty)
        write_glb(path, name, {k: S.smaller(done[i], .96) if k.startswith("h_") else done[i] for k, i in parts.items()}, rig, how)
if __name__ == "__main__": main(sys.argv[1:] or ["stag", "peacock", "moth", "tools"])

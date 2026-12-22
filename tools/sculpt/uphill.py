"""Sculpts the way from the seaside up to the mountain town into godot/showcase/uphill.glb: tea bushes, a drying hut, a tea stall under a red umbrella,
fish streamers, bamboo, stone lanterns, the small stone travellers who wait beside the path, and the trestle that carries the tram uphill.
Everything stands on y = 0 and faces +Z. A name like "stall_cloth" is one part of "stall".
Usage: python tools/sculpt/uphill.py [name ...]      (with names it only writes those, to uphill_part.glb)
"""
from village import *
from seaside import rope, tilt, ring
from village_more import mir, polar, planks, rnd
from newcomers import turn
import sculpt

X, Y, Z = (lambda p: p[..., 0]), (lambda p: p[..., 1]), (lambda p: p[..., 2])
least = lambda *a: np.minimum.reduce(a)
# ---- tea: 2 m of a clipped row along X -------------------------------------------
tea = lambda p: np.maximum(np.hypot(np.maximum(np.abs(X(p)) - .80, 0) * 1.6, np.hypot(Z(p) * 1.12, (Y(p) - .18) * 1.05)) - .60 + .05 * np.abs(np.sin(X(p) * 9 + 2 * np.sin(Z(p) * 7))) + lumps(p, .05, 9.), -.1 - Y(p)) * .8
def tea_tips(p):                                   # the young leaves that are picked
    d = far(p)
    for i in range(34): x = -1.05 + 2.1 * rnd(i); z = (rnd(i + 50) - .5) * .8; q = p - V(x, .18 + np.sqrt(max(.36 - (z * 1.12) ** 2, .02)) * .95, z); a = i * 2.4; u, v = turn(X(q), Z(q), a); d = np.minimum(d, ell(np.stack([np.abs(u) - .035, Y(q) - .5 * np.abs(u), v], -1), (0, 0, 0), (.045, .014, .022)))
    return d
# ---- the hut where leaves are dried --------------------------------------------------
def hut(p):
    q = mir(p); d = least(bar(q, (1.7, -.4, 1.25), (1.7, 2.35, 1.25), (.09, .09)), box(q, (0, 2.3, 1.25), (1.9, .08, .08), .02), box(q, (1.7, 2.3, 0), (.08, .08, 1.4), .02), box(p, (0, .32, 0), (1.85, .06, 1.35), .02) + planks(X(p), .3, .012)); return least(d, bar(q, (1.7, 1.6, 1.25), (1.1, 2.3, 1.25), (.05, .05)))
def thatch(p):
    x, y, z = np.abs(X(p)), Y(p), np.abs(Z(p)); h = 3.95 - .92 * np.maximum(z * 1.15, (x - .75) * 1.0); s = np.abs(np.arctan2(X(p), Z(p)) * 9 % 1 - .5); r = np.maximum((np.abs(y - h + .16) - .20) * .72, np.maximum(x - 2.45, z - 1.95)); return smin(r, np.maximum(np.hypot(y - 3.98, Z(p)) - .20, x - .95), .08) + .025 * np.abs(np.sin(X(p) * 17 + Z(p) * 5)) * np.abs(np.sin(Z(p) * 15)) + noise(p * 3) * .02
thatch_tie = lambda p: np.maximum(np.maximum(np.hypot(Y(p) - 3.98, Z(p)) - .235, .15 - np.hypot(Y(p) - 3.98, Z(p))), np.abs(np.abs(X(p) * 1.0) % .6 - .3) - .035 + 9 * (np.abs(X(p)) > 1.0))
def trays(p, leaf=False):
    d = far(p)
    for i, (y, z) in enumerate(((.62, .1), (1.05, -.1), (1.48, -.3))):
        for x in (-.85, .85): q = p - V(x, y, z); r = np.hypot(X(q), Z(q)); d = np.minimum(d, np.maximum(r - .54, np.abs(Y(q) - .045) - .035) - .012 * np.sin(X(q) * 24) * np.sin(Z(q) * 24) if leaf else least(np.maximum(np.abs(r - .60) - .03, np.abs(Y(q) - .03) - .06), np.maximum(r - .60, np.abs(Y(q)) - .02)))
    return d if leaf else least(d, bar(mir(p), (1.55, .35, .55), (1.55, 1.7, .55), (.04, .04)), *[box(p, (0, y - .05, z + s), (1.6, .025, .03), .01) for y, z in ((.62, .1), (1.05, -.1), (1.48, -.3)) for s in (-.35, .35)])
# ---- a tea stall: a bench with a red cloth under a red paper umbrella -----------------
def stall(p): q = mir(p); return least(box(q, (0, .42, 0), (1.15, .05, .48), .02), bar(q, (.95, -.05, .36), (.95, .42, .36), (.05, .05)))
stall_cloth = lambda p: np.maximum(np.maximum(np.abs(box(p, (0, .40, 0), (.92, .10, .54), .03)) - .014, .20 + .02 * np.sin(X(p) * 9) - Y(p)), -9.)
um = lambda p: np.hypot(X(p) + .2, Z(p) + .75); uy = lambda p: 3.02 - .30 * um(p) - .06 * um(p) ** 2
def umbrella(p): a = np.arctan2(X(p) + .2, Z(p) + .75); k = np.abs((a / (np.pi / 12)) % 1 - .5); return np.maximum(np.maximum((np.abs(Y(p) - uy(p) + .06 * um(p) * (.5 - k)) - .022) * .9, um(p) - 1.72), 0 * k - 9)
umbrella_ring = lambda p: np.maximum((np.abs(Y(p) - uy(p) + .02) - .042) * .9, np.minimum(np.abs(um(p) - 1.66) - .06, np.abs(um(p) - .62) - .07))
umbrella_pole = lambda p: least(cap(p, (-.2, -.1, -.75), (-.2, 3.18, -.75), .045, .035), L(p - V(-.2, 3.2, -.75)) - .07, np.maximum(np.hypot(X(p) + .2, Z(p) + .75) - .26, np.abs(Y(p) - .10) - .12))
def cups(p):
    d = far(p)
    for x, z in ((-.35, .10), (.05, -.12), (.55, .12)): q = p - V(x, .52, z); r = np.hypot(X(q), Z(q)); d = np.minimum(d, np.maximum(np.maximum(r - .045 - .15 * np.clip(Y(q), 0, .1), np.abs(Y(q) - .05) - .05), -np.maximum(r - .045, .04 - Y(q))))
    q = p - V(.30, .60, -.12); return least(d, ell(q, (0, 0, 0), (.13, .10, .13)), rope(q, [(.10, -.01, 0), (.18, .03, 0), (.21, .09, 0)], [.03, .018], .01, 3), L(q - V(0, .11, 0)) - .025, np.hypot(np.hypot(X(q), (Y(q) - .08) * .8) - .11, Z(q)) - .010 + 9 * (Y(q) < .06))
dango = lambda p: least(*[L(p - V(-.70 + .10 * j + .0 * i, .555, -.12 + .085 * i)) - .040 for j in range(3) for i in range(3)])
dango_stick = lambda p: least(box(p, (-.60, .505, .02), (.22, .012, .24), .01), *[cap(p, (-.70 + .10 * j, .555, -.16), (-.70 + .10 * j, .555, .22), .008, .008) for j in range(3)])
# ---- streamers: three cloth fish on a pole. They swim along +X -------------------------
FI = ((4.75, 1.9, .30), (3.85, 1.55, .25), (3.05, 1.25, .21))
def fish_(p, i): y, l, r = FI[i]; t = np.clip((X(p) - .25) / l, 0, 1); c = y + .10 * np.sin(t * 6 + i) - .25 * t; return p - np.stack([0 * t + .25, c, .10 * np.sin(t * 5 + 1 + i) * t], -1), t, l, r
def streamer(i):
    def f(p): q, t, l, r = fish_(p, i); w = r * np.interp(t, [0, .10, .45, .78, .86, 1], [.80, 1, .92, .45, .55, 1.15]).astype(np.float32); k = np.interp(t, [.7, .9], [1, .12]).astype(np.float32); return np.maximum(np.hypot(Y(q), Z(q) / k) * 1. - w, np.maximum(-X(q), X(q) - l + .35 * np.clip(t - .8, 0, 1) * 5 * (r - np.abs(Y(q))))) * np.minimum(k * 1.5, .8)
    return f
def fish_scales(p):
    d = far(p)
    for i in range(3): q, t, l, r = fish_(p, i); a = np.arctan2(Z(q), Y(q)); row = np.floor(t * 9); s = np.hypot((t * 9 % 1 - .2), ((a / .62 + .5 * (row % 2)) % 1 - .5) * 1.1); d = np.minimum(d, np.maximum(np.abs(streamer(i)(p)) - .010, np.maximum(np.abs(s - .52) - .09, np.maximum(.28 - t, t - .74)) * .2))
    return d
fish_eye = lambda p: least(*[(lambda q, t, l, r: np.maximum(np.abs(streamer(i)(p)) - .012, np.maximum(np.hypot(X(q) - .22 * l / 1.5, Y(q) - .06) - .30 * r, .02 - np.abs(Z(q)))))(*fish_(p, i)) for i in range(3)])
fish_pupil = lambda p: least(*[(lambda q, t, l, r: np.maximum(np.abs(streamer(i)(p)) - .018, np.maximum(np.hypot(X(q) - .22 * l / 1.5, Y(q) - .06) - .15 * r, .02 - np.abs(Z(q)))))(*fish_(p, i)) for i in range(3)])
fish_pole = lambda p: least(cap(p, (0, -.6, 0), (0, 5.4, 0), .06, .04), L(p - V(0, 5.5, 0)) - .10, *[cap(p, (0, y, 0), (.27, y, 0), .012, .012) for y, l, r in FI])
# ---- bamboo --------------------------------------------------------------------------
BA = [(-.55, .2, 7.2, .5, .070), (.25, -.35, 8.0, -.4, .078), (.6, .45, 6.4, 1.2, .062), (-.15, .65, 7.6, 2.2, .070), (-.7, -.55, 6.8, 3.6, .064)]
def bam_at(s, t): x, z, h, a, r = s; return V(x + .9 * t ** 2.4 * np.cos(a), h * t, z + .9 * t ** 2.4 * np.sin(a))
def bamboo(p):
    d = far(p)
    for s in BA: pts = [tuple(bam_at(s, t)) for t in np.linspace(-.03, 1, 8)]; d = np.minimum(d, chain_(p, pts, s[4]))
    return d - .010 * (np.abs((Y(p) / .48) % 1 - .5) > .46)
def chain_(p, pts, r): return least(*[cap(p, a, b, r * (1 - i * .10), r * (.9 - i * .10)) for i, (a, b) in enumerate(zip(pts, pts[1:]))])
def bam_leaf(p):
    d = far(p); n = 0
    for s in BA:
        for t in (.50, .62, .72, .82, .91, .99):
            for k in range(3):
                n += 1; a = n * 2.4; c = bam_at(s, t) + V(np.cos(a), -.10, np.sin(a)) * .42; q = p - c; u, w = X(q) * np.cos(a) + Z(q) * np.sin(a), Z(q) * np.cos(a) - X(q) * np.sin(a); v = Y(q) + .55 * u + .5 * u * np.abs(u); fan = np.abs((np.arctan2(w, u + .5) / .30) % 1 - .5); d = np.minimum(d, np.maximum(ell(np.stack([u, v * 1.0, w], -1), (0, 0, 0), (.50, .045, .30)) + .10 * fan * np.clip(u + .3, 0, 1), -9.))
    return d * .8
# ---- stone lantern, and a traveller with a suitcase --------------------------------------
def slant(p, y, r0, r1, h, n=6): a = np.arctan2(X(p), Z(p)); k = np.cos((a + np.pi / n) % (2 * np.pi / n) - np.pi / n) * np.hypot(X(p), Z(p)); t = np.clip((Y(p) - y) / h, 0, 1); return np.maximum(k - r0 - (r1 - r0) * t, np.abs(Y(p) - y - h / 2) - h / 2) * .85
def toro(p): cage = np.maximum(slant(p, 1.12, .24, .24, .36), -np.minimum(np.maximum(np.abs(X(p)) - .12, np.abs(Y(p) - 1.30) - .12), np.maximum(np.abs(Z(p)) - .12, np.abs(Y(p) - 1.30) - .12))); return least(slant(p, -.1, .40, .36, .24), slant(p, .12, .16, .13, .86), slant(p, .94, .20, .36, .18), cage, slant(p, 1.48, .52, .12, .28) , slant(p, 1.46, .53, .53, .05), ell(p, (0, 1.86, 0), (.10, .14, .10))) + noise(p * 4) * .015
toro_fire = lambda p: ell(p, (0, 1.29, 0), (.13, .12, .13))
def jizo(p):
    body = smin(np.maximum(np.hypot(X(p), Z(p) * 1.12) - np.interp(Y(p), [0, .1, .55, .85], [.30, .29, .24, .15]).astype(np.float32), np.maximum(-Y(p) - .1, Y(p) - .84)), ell(p, (0, 1.02, .01), (.215, .235, .205)), .05); q = np.stack([np.abs(X(p)), Y(p), Z(p)], -1); body = smin(body, cap(q, (.20, .62, .02), (.06, .52, .24), .07, .055), .04); body = np.minimum(body, ell(q, (.215, 1.0, .0), (.035, .075, .045))); face_ = np.maximum(least(np.abs(np.hypot(np.abs(X(p)) - .085, Y(p) - 1.045) - .040) - .010 + 9 * (Y(p) > 1.045), np.abs(np.hypot(X(p), Y(p) - .965) - .035) - .009 + 9 * (Y(p) > .955)), .1 - Z(p)); return np.maximum(body, -np.maximum(face_, -.022 - body)) + noise(p * 5) * .012
jizo_scarf = lambda p: smin(ring(p, .815, .165, .050), np.maximum(ell(p, (.07, .66, .245), (.060, .17, .030)), -9.), .03)
def jizo_hat(p): r = np.hypot(X(p), Z(p)); return np.maximum(np.abs(Y(p) - 1.34 + .52 * r) * .88 - .020 - .008 * np.abs(np.sin(r * 46)), r - .40)
def jizo_case(p): q = p - V(.42, .20, .12); return least(box(q, (0, 0, 0), (.13, .19, .24), .03), np.hypot(np.hypot((Y(q) - .19) * .9, Z(q)) - .07, X(q)) - .014)
jizo_case_iron = lambda p: (lambda q: least(*[box(q, (0, 0, s * .14), (.138, .197, .020), .01) for s in (-1, 1)], *[box(np.abs(q), (.115, .175, .222), (.028, .028, .028), .01)]))(p - V(.42, .20, .12))
# ---- the trestle: 4 m of deck along X with one bent under it ------------------------------
def trestle(p):
    q = np.stack([X(p), Y(p), np.abs(Z(p))], -1); d = least(box(q, (0, -.22, .72), (2.02, .14, .10), .02), box(p, (0, -.46, 0), (.13, .12, 1.45), .02), bar(q, (0, -.5, .85), (0, -9., 2.3), (.12, .12)))
    for y0, y1 in ((-.6, -3.0), (-3.0, -5.6), (-5.6, -8.4)):
        w0, w1 = .87 - (y0 + .5) * .17, .87 - (y1 + .5) * .17; d = np.minimum(d, box(p, (0, y1, 0), (.07, .09, w1 + .15), .02)); d = least(d, bar(p, (.10, y0, -w0), (.10, y1, w1), (.045, .045)), bar(p, (-.10, y0, w0), (-.10, y1, -w1), (.045, .045)))
    return d
gate = lambda p: least(box(p, (0, .55, 0), (.16, .58, .16), .03), box(p, (-.42, .95, .0), (.26, .20, .14), .03)); gate_arm = lambda p: np.maximum(np.maximum(np.abs(Y(p) - .98) - .065, np.abs(Z(p) - .20) - .03), np.maximum(-X(p) - .6, X(p) - 4.6)); gate_band = lambda p: np.maximum(gate_arm(p) - .008, np.abs((X(p) / .8) % 1 - .5) * .8 - .2)

BB = (-1.9, -.4, -1.9), (1.9, 8.2, 1.9); UB = (-2.0, -.12, -2.6), (1.6, 3.35, 1.05); FB = (-.15, 2.2, -.6), (2.5, 5.3, .6); J = (-.45, -.05, -.45), (.6, 1.4, .45); LB = (-.62, -.12, -.62), (.62, 2.05, .62); HB = (-2.6, -.4, -2.1), (2.6, 4.3, 2.1)
T = {"tea": (tea, (-1.3, -.12, -.7), (1.3, .95, .7), .040), "tea_tips": (tea_tips, (-1.2, .3, -.6), (1.2, .95, .6), .020), "dry": (hut, *HB, .038), "dry_roof": (thatch, *HB, .055), "dry_tie": (thatch_tie, (-1.1, 3.6, -.35), (1.1, 4.3, .35), .030), "dry_trays": (trays, (-1.7, .3, -1.0), (1.7, 1.8, 1.0), .024), "dry_leaf": (lambda p: trays(p, True), (-1.6, .55, -1.0), (1.6, 1.65, 1.0), .028),
     "stop": (stall, (-1.3, -.08, -.6), (1.3, .55, .6), .025), "stop_cloth": (stall_cloth, (-1.0, .15, -.65), (1.0, .58, .65), .018), "stop_umbrella": (umbrella, *UB, .030), "stop_ring": (umbrella_ring, *UB, .026), "stop_pole": (umbrella_pole, *UB, .026), "stop_cups": (cups, (-.5, .48, -.35), (.7, .85, .3), .012), "stop_dango": (dango, (-.8, .48, -.2), (-.4, .62, .15), .012), "stop_stick": (dango_stick, (-.9, .48, -.3), (-.3, .6, .32), .010),
     "fish": (fish_pole, (-.15, -.65, -.15), (.35, 5.65, .15), .020), "fish_a": (streamer(0), *FB, .024), "fish_b": (streamer(1), *FB, .024), "fish_c": (streamer(2), *FB, .024), "fish_scales": (fish_scales, *FB, .016), "fish_eye": (fish_eye, *FB, .016), "fish_pupil": (fish_pupil, *FB, .014),
     "bamboo": (bamboo, *BB, .030), "bamboo_leaf": (bam_leaf, *BB, .032), "toro": (toro, *LB, .022), "toro_fire": (toro_fire, (-.2, 1.1, -.2), (.2, 1.5, .2), .025), "jizo": (jizo, *J, .016), "jizo_scarf": (jizo_scarf, *J, .014), "jizo_hat": (jizo_hat, (-.45, 1.05, -.45), (.45, 1.42, .45), .014), "jizo_case": (jizo_case, (.2, -.05, -.2), (.6, .5, .42), .014), "jizo_iron": (jizo_case_iron, (.2, -.05, -.2), (.6, .5, .42), .011),
     "trestle": (trestle, (-2.1, -9.0, -2.6), (2.1, 0, 2.6), .048), "gate": (gate, (-.8, -.05, -.3), (.3, 1.25, .3), .022), "gate_arm": (gate_arm, (-.7, .85, .1), (4.7, 1.1, .3), .022), "gate_band": (gate_band, (-.7, .85, .1), (4.7, 1.1, .3), .020)}
KEEP = {"tea": .08, "tea_tips": .10, "bamboo": .10, "bamboo_leaf": .12, "trestle": .10}
def one(k): return k, (thin(T[k][0], sculpt.mesh(*T[k]), KEEP[k]) if k in KEEP else mesh(*T[k]))
if __name__ == "__main__":
    import multiprocessing as mp, time
    only = sys.argv[1:]; jobs = [k for k in T if not only or k.split("_")[0] in only]; t = time.time()
    with mp.get_context("fork").Pool(4) as pool: made = dict(pool.imap_unordered(one, sorted(jobs, key=lambda k: k.split("_")[0] not in ("bamboo", "trestle", "dry")), 1))
    print(round(time.time() - t), "s", {k: len(m[2]) for k, m in made.items()}); assert all(len(made[k][2]) for k in made), [k for k in made if not len(made[k][2])]
    write_scenery(OUT / ("uphill_part.glb" if only else "uphill.glb"), made)

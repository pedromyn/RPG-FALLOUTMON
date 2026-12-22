"""Sculpts Filamoth and Sodger into godot/showcase/<name>.glb with a face sheet each.
Usage: python tools/sculpt/monsters.py [name ...]
"""
import pathlib, sys
import numpy as np
from sculpt import *
from face import patch, sheet

OUT = pathlib.Path(__file__).resolve().parents[2] / "godot/showcase"
ss = lambda a, b, x: (lambda t: t * t * (3 - 2 * t))(np.clip((x - a) / (b - a), 0, 1))
turn = lambda a, b, r: (a * np.cos(r) + b * np.sin(r), -a * np.sin(r) + b * np.cos(r))
def disc(p, y0, y1, r, rnd=.01, c=(0, 0)): return cyl(p - V(c[0], 0, c[1]), y0, y1, r, rnd)
def ring(p, y, r, w, c=(0, 0)): return np.hypot(np.hypot(p[..., 0] - c[0], p[..., 2] - c[1]) - r, p[..., 1] - y) - w
def chain(p, pts, radii, k=.02):
    d = None
    for a, b, r0, r1 in zip(pts, pts[1:], radii, radii[1:]):
        c = cap(p, a, b, r0, r1); d = c if d is None else smin(d, c, k)
    return d
def shell(d, t=.006): return np.abs(d) - t

def build(name, bones, parts, skin, face):
    """parts: name -> (shape, low corner, high corner, step, bone). A bone ending in _ picks left (+X) or right by side; "skin" blends."""
    names = [b[0] for b in bones]; made, bind = {}, {}
    for k, (f, lo, hi, h, bone) in parts.items():
        made[k] = f if isinstance(f, tuple) else thin(f, mesh(f, lo, hi, h), .5); bind[k] = bone
    head, x, y, look, bone, off = face; made["face"] = patch(head, x, y, 40, 28, off, look.get("depth", (0, .7))); bind["face"] = bone
    def weights(part, v):
        W = np.zeros((len(v), len(bones)), np.float32); b = bind[part]
        def put(bone, amount):
            if bone.endswith("_"):
                l = ss(-.02, .02, v[:, 0]); W[:, names.index(bone + "l")] += amount * l; W[:, names.index(bone + "r")] += amount * (1 - l)
            else: W[:, names.index(bone)] += amount
        if callable(b):
            for bone, w in b(v).items(): put(bone, w)
        elif b != "skin": put(b, np.ones(len(v), np.float32))
        else:
            rest = np.ones(len(v), np.float32); c = skin["core"](v)
            for bone, limb, k, mask in skin["limbs"]:
                a = rest * np.clip(.5 + (c - limb(v) - k * .3) / k, 0, 1) * mask(v); put(bone, a); rest = rest - a
            lo, hi = skin["neck"]; h = ss(lo, hi, v[:, 1]); put("head", rest * h); put("body", rest * (1 - h))
        o = np.argsort(-W, 1)[:, :4]; w = np.take_along_axis(W, o, 1); return o.astype(np.uint8), (w / w.sum(1, keepdims=True)).astype(np.float32)
    write_glb(OUT / f"{name}.glb", name.capitalize(), made, bones, weights); sheet(x, y, look).save(OUT / f"{name}_face.png")
def tilt_(p, c, rx=0., rz=0.): q = p - c; y, z = turn(q[..., 1], q[..., 2], rx); x, y = turn(q[..., 0], y, rz); return np.stack([x, y, z], -1)
always = lambda v: np.ones(len(v), np.float32)

# ---- Filamoth: a fluffy moth whose belly is a light bulb ---------------
def filamoth():
    def tuft(p, c, r, n, amp):
        q = p - V(*c); a = np.arctan2(q[..., 0], q[..., 2]); e = np.arctan2(q[..., 1], np.hypot(q[..., 0], q[..., 2]))
        return ell(p, c, r) - amp * np.abs(np.sin(a * n + np.sin(e * 5))) * np.cos(e) ** 2
    head = lambda p: ell(p, (0, .93, .02), (.265, .225, .225))
    def fur(p):
        d = smin(head(p), ell(p, (0, 1.12, .03), (.085, .075, .08)), .05)
        for m in (-1, 1): d = smin(d, cap(p, (m * .20, .86, .03), (m * .305, .81, .02), .055, .012), .04)
        return smin(d, cap(p, (0, 1.14, .05), (.055, 1.23, .08), .035, .008), .03)
    def ruff(p):
        q = p - V(0, .70, .02); a = np.arctan2(q[..., 0], q[..., 2]); r = np.hypot(q[..., 0], q[..., 2]); w = np.abs(((a * 11 / (2 * np.pi)) % 1) - .5) * 2
        return smin(ell(p, (0, .70, .02), (.215, .095, .195)), np.hypot(r - .185 - .035 * w, (q[..., 1] + .045 + .035 * w) * .9) - .028 - .016 * w, .03)
    arms = lambda p: cap(sx(p), (.13, .62, .10), (.175, .53, .18), .045, .034)
    torso = lambda p: smin(ell(p, (0, .60, 0), (.150, .13, .14)), arms(p), .03)
    def brass(p):
        d = disc(p, .435, .53, .105, .02)
        for y in (.448, .482, .516): d = np.minimum(d, ring(p, y, .106, .0135))
        return d
    bulb = lambda p: smin(ell(p, (0, .235, 0), (.185, .185, .185)), disc(p, .36, .45, .088), .07)
    def filament(p):
        d = np.full(p.shape[:-1], 9., np.float32); xs = np.linspace(-.075, .075, 31); pts = [(x, .235 + .032 * np.sin(x * 210), .030 * np.cos(x * 210)) for x in xs]
        for a, b in zip(pts, pts[1:]): d = np.minimum(d, cap(p, a, b, .0095))
        for m in (-1, 1): d = np.minimum(d, cap(p, (m * .075, .235, 0), (m * .035, .42, 0), .0065))
        return d
    def wing2d(p, hind):
        q = sx(p); x, y = q[..., 0] - .10, q[..., 1] - (.62 if hind else .70)
        x, y = turn(x, y, -.62 if hind else .55); a = np.arctan2(y, x - .25)
        r = np.hypot((x - (.21 if hind else .32)) / (1 if hind else 1.30), y * (1.12 if hind else 1.05)) - (.205 if hind else .255) - .012 * np.cos(a * 9)
        return smin(r, np.maximum(np.abs(y) - .05, np.abs(x - .06) - .12), .06), x, y
    plate = lambda p, hind, t: np.abs(p[..., 2] + (.115 if hind else .085) + .10 * np.abs(p[..., 0])) - t
    def wings(hind):
        return lambda p: smax(wing2d(p, hind)[0], plate(p, hind, .013), .012)
    def band(hind):
        def f(p):
            r, x, y = wing2d(p, hind); a = np.arctan2(y, x - .25); return smax(np.maximum(np.maximum(r + .004, -(r + .058 + .016 * np.cos(a * 9))), .13 - x), plate(p, hind, .017), .006)
        return f
    def spot(hind, r0, r1):
        def f(p):
            _, x, y = wing2d(p, hind); e = np.hypot(x - (.25 if hind else .40), y) * (1.35 if hind else 1); return smax(np.maximum(e - r1, r0 - e), plate(p, hind, .0195), .004)
        return f
    def antennae(p):
        q = sx(p); pts = [(.08, 1.11, .05), (.13, 1.25, .08), (.22, 1.35, .11), (.31, 1.36, .13)]; d = chain(q, pts, [.017, .013, .011, .010])
        for i in range(9):
            t = .22 + i * .075; j = min(int(t * 3), 2); f = t * 3 - j; c = V(*pts[j]) * (1 - f) + V(*pts[j + 1]) * f; l = .070 * np.sin(np.pi * (.25 + i / 11))
            for s in (-1, 1): d = np.minimum(d, cap(q, c, c + V(.030 - s * .5 * l * (i / 9), s * l * (1 - .3 * i / 9), 0), .0085, .005))
        return d
    tips = lambda p: L(sx(p) - V(.325, 1.36, .13)) - .032
    B = [("root", None, (0, 0, 0)), ("body", 0, (0, .58, 0)), ("head", 1, (0, .78, 0)), ("wing_l", 1, (.10, .70, -.09)), ("wing_r", 1, (-.10, .70, -.09)), ("hind_l", 1, (.10, .62, -.12)), ("hind_r", 1, (-.10, .62, -.12)),
         ("ant_l", 2, (.08, 1.11, .05)), ("ant_r", 2, (-.08, 1.11, .05)), ("tail", 1, (0, .50, 0)), ("arm_l", 1, (.13, .62, .10)), ("arm_r", 1, (-.13, .62, .10))]
    wide = ((-.98, .30, -.24), (.98, 1.36, .0)); low = ((-.68, .06, -.22), (.68, .84, -.05))
    P = {"fur": (fur, (-.36, .64, -.26), (.36, 1.28, .30), .009, "head"), "ruff": (ruff, (-.29, .54, -.25), (.29, .82, .29), .008, "body"), "torso": (torso, (-.24, .44, -.17), (.24, .76, .24), .009, "skin"),
         "brass": (brass, (-.14, .41, -.14), (.14, .55, .14), .006, "tail"), "bulb": (bulb, (-.21, .03, -.21), (.21, .47, .21), .009, "tail"), "filament": (filament, (-.10, .18, -.06), (.10, .44, .06), .0048, "tail"),
         "wing": (wings(False), *wide, .0095, "wing_"), "wing_band": (band(False), *wide, .0085, "wing_"), "spot_ring": (spot(False, .070, .105), *wide, .0085, "wing_"), "spot": (spot(False, 0, .072), *wide, .0085, "wing_"),
         "hind": (wings(True), *low, .0095, "hind_"), "hind_band": (band(True), *low, .0085, "hind_"), "hind_spot": (spot(True, 0, .055), *low, .0085, "hind_"),
         "antenna": (antennae, (-.40, 1.04, 0), (.40, 1.46, .20), .0055, "ant_"), "tip": (tips, (-.37, 1.31, .08), (.37, 1.41, .18), .006, "ant_")}
    look = dict(eye=(.118, .915, .062, .080), iris=((40, 60, 150), (90, 230, 240)), ink=(48, 30, 52), pupil="bolt", lash=2, cheek=(.196, .838, (255, 150, 130)), mouth=(.835, "small"), grin=.030)
    build("filamoth", B, P, dict(core=lambda p: ell(p, (0, .60, 0), (.15, .13, .14)), limbs=[("arm_", arms, .05, always)], neck=(.9, 1.)), (head, (-.24, .24), (.775, 1.03), look, "head", .004))

# ---- Sodger: a badger with a living lawn on its back -------------------
def sodger():
    skull = lambda p: smin(ell(p, (0, .70, .02), (.300, .235, .245)), ell(p, (0, .625, .205), (.125, .085, .110)), .07)
    torso = lambda p: ell(p, (0, .33, 0), (.315, .30, .275)); core = lambda p: smin(skull(p), torso(p), .06)
    arms = lambda p: cap(sx(p), (.26, .43, .08), (.315, .25, .19), .072, .080)
    legs = lambda p: ell(sx(p), (.165, .065, .13), (.110, .070, .155))
    tail = lambda p: cap(p, (0, .18, -.22), (0, .20, -.30), .075, .045)
    def coat(p): return smin(smin(smin(torso(p), arms(p), .04), legs(p), .04), tail(p), .05)
    ears = lambda p: ell(sx(p), (.262, .905, .03), (.082, .086, .048))
    inner = lambda p: ell(sx(p), (.265, .903, .073), (.048, .052, .022))
    def mask(p):                                    # the badger's two dark stripes, running back over each eye
        x = np.abs(p[..., 0]); c = .125 + .05 * np.clip(p[..., 1] - .66, -.2, 1); w = .066 + .06 * np.clip(p[..., 1] - .60, -1, .3)
        return smax(smax(skull(p) - .006, np.abs(x - c) - w, .010), np.maximum(.565 - p[..., 1], -.02 - p[..., 2]), .02)
    nose = lambda p: ell(p, (0, .665, .305), (.044, .030, .028))
    bib = lambda p: smax(smax(torso(p) - .007, np.hypot(p[..., 0] / .19, (p[..., 1] - .30) / .22) * .19 - .19, .01), .05 - p[..., 2], .01)
    def claws(p):
        q = sx(p); d = np.full(p.shape[:-1], 9., np.float32)
        for dx in (-.052, 0, .052): d = np.minimum(d, np.minimum(cap(q, (.165 + dx, .05, .255), (.165 + dx, .030, .312 - abs(dx) * .5), .022, .008), cap(q, (.318 + dx * .8, .215, .245), (.318 + dx * .8, .165, .285), .020, .007)))
        return d
    edge = lambda p, a: .022 * np.sin(p[..., 0] * 31 + a) + .014 * np.sin(p[..., 1] * 43 + p[..., 2] * 17 + a)
    def cape(p, t, cut):                            # a lawn over the crown and the nape
        hood = np.maximum(.868 - p[..., 1] - 1.0 * np.clip(-p[..., 2], 0, .28), p[..., 2] - .17)
        return smax(core(p) - t, hood + cut + edge(p, 1), .03)
    soil = lambda p: smax(cape(p, .040, 0), -(core(p) + .01), .005)
    turf = lambda p: smax(cape(p, .072, .014), -(core(p) - .030), .008)
    def blades():
        rng = np.random.default_rng(4); v, n, t = mesh(turf, (-.38, .1, -.36), (.38, 1.04, .22), .02); out = n[:, 1] * .7 - n[:, 2] * .8 + .25; pick = rng.permutation(np.flatnonzero((core(v) > .066) & (out > .25)))[:900]
        vs, ns, ts, us = [], [], [], []
        for i in pick:
            o, m = v[i] - n[i] * .012, n[i]; up = m * .75 + V(0, .55 if m[1] > .1 else -.12, 0) + rng.normal(0, .22, 3); up /= L(up); s = np.cross(up, rng.normal(size=3)); s /= L(s); h = rng.uniform(.06, .125); w = .0105; b = len(vs) * 5
            vs.append([o - s * w, o + s * w, o + up * h * .55 - s * w * .7, o + up * h * .55 + s * w * .7, o + up * h + m * h * .12]); ns.append([m] * 5); us.append([[0, 0], [0, 0], [0, .03], [0, .03], [0, .12]]); ts += [[b, b + 1, b + 3], [b, b + 3, b + 2], [b + 2, b + 3, b + 4]]
        return tuple(np.array(a, dt).reshape(-1, c) for a, dt, c in ((vs, np.float32, 3), (ns, np.float32, 3), (ts, np.int64, 3), (us, np.float32, 2)))
    spots = [(.10, 1.0, .10), (-.17, .97, .04), (-.02, 1.03, -.08), (.20, .95, -.10)]
    def flower(k):
        def f(p):
            d = np.full(p.shape[:-1], 9., np.float32)
            for i, c in enumerate(spots):
                c = V(*c); e = .004; g = np.array([core((c + V(*(e * (np.arange(3) == a))))[None])[0] - core((c - V(*(e * (np.arange(3) == a))))[None])[0] for a in range(3)]); g /= L(g); o = c - g * (core(c[None])[0] - .125); s = np.cross(g, V(0, .3, 1)); s /= L(s); u = np.cross(g, s)
                q = p - o.astype(np.float32); z = q @ g.astype(np.float32); x, y = q @ s.astype(np.float32), q @ u.astype(np.float32); r = np.hypot(x, y); a = np.arctan2(y, x)
                d = np.minimum(d, L(q) - .021 if k else smax(r - .036 - .018 * np.cos(a * 6), np.abs(z - r * .15) - .008, .006))
            return d
        return f
    # a forest warden's cloak: a long leaf-hemmed cape, a shoulder cape over it, moss for a collar and a gold clasp
    ang = lambda p: np.arctan2(p[..., 0], p[..., 2] + .02); rad = lambda p: np.hypot(p[..., 0], (p[..., 2] + .02) * 1.02)
    def scallop(a, n): u = np.abs(((a * n / np.pi) % 1) - .5) * 2; return u ** 1.6      # 0 at a leaf's tip, 1 between two leaves
    def sheet_(p, y0, y1, r0, r1, open_, n, deep, folds, t=.012):
        y = p[..., 1]; a = ang(p); k = np.clip((y1 - y) / (y1 - y0), 0, 1.1); r = r0 + (r1 - r0) * k ** .75 + folds * k * np.cos(a * n * 2)
        return smax(smax(np.abs(rad(p) - r) * .9 - t, np.maximum(y0 + deep * scallop(a, n) - y, y - y1), .008), (open_(y) - np.abs(a)) * .3, .010)
    side_ = lambda y: .62 + .92 * np.clip((.47 - y) / .13, 0, 1)
    cloak = lambda p: sheet_(p, .035, .56, .235, .455, side_, 7, .070, .020)
    lining = lambda p: sheet_(p, .060, .54, .220, .438, lambda y: side_(y) + .02, 7, .070, .020, .006)
    cape_ = lambda p: sheet_(p, .345, .585, .225, .425, lambda y: .36 + .5 * np.clip(.52 - y, 0, 1), 8, .055, .008)
    hem = lambda p: np.minimum(np.maximum(np.abs(cape_(p)) - .006, p[..., 1] - .375 - .055 * scallop(ang(p), 8)), np.maximum(np.abs(cloak(p)) - .006, p[..., 1] - .068 - .070 * scallop(ang(p), 7)))
    vein_ = lambda p: np.maximum(np.maximum(np.abs(cape_(p)) - .0055, np.abs(((ang(p) * 8 / np.pi) % 1) - .5) * .13 - .0045), np.maximum(p[..., 1] - .50, .37 - p[..., 1]))
    collar = lambda p: np.hypot(rad(p) - .250, (p[..., 1] - .548 - .035 * np.clip(-p[..., 2] * 3, 0, 1)) * 1.1) - .050 - .010 * np.sin(p[..., 0] * 70 + p[..., 1] * 40) * np.sin(p[..., 2] * 66) - .008 * np.sin(ang(p) * 17 + p[..., 1] * 60)
    K = V(0, .470, .318); kq = lambda p: tilt_(p, K, .30)
    def clasp(p): q = kq(p); x, y = np.abs(q[..., 0]), q[..., 1]; return np.minimum(smax(np.hypot(x, y) - .054, np.abs(q[..., 2]) - .014, .006), smax(np.maximum(np.abs(x - .098) - .050 * np.sqrt(np.clip(1 - (y / .036) ** 2, 0, 1)), np.abs(y - .010) - .034), np.abs(q[..., 2] + .012 + 1.2 * x * x) - .010, .006))
    gem = lambda p: ell(kq(p), (0, 0, .014), (.030, .034, .018))
    # bark on one shoulder, with mushrooms growing out of it
    def bark(p): q = tilt_(p, V(-.300, .475, .030), 0, .75); s = ell(q, (0, 0, 0), (.150, .092, .165)); return smax(np.abs(s) - .016 - .007 * np.sin(q[..., 0] * 46 + 9 * q[..., 2]) - .004 * np.sin(q[..., 2] * 80), -q[..., 1] - .004 + .018 * np.sin(q[..., 2] * 38), .008)
    M = [((-.345, .555, .095), .066, .5), ((-.395, .520, -.005), .050, .8), ((-.300, .590, -.030), .044, .3)]
    def shroom(k):
        def f(p):
            d = np.full(p.shape[:-1], 9., np.float32)
            for c, s, r in M:
                q = tilt_(p, V(*c), 0, r); y, h = q[..., 1], np.hypot(q[..., 0], q[..., 2])
                if k == 0: e = smax(L(q * V(1, 1.25, 1) - V(0, s * .75, 0)) - s, s * .55 - y, .006)
                elif k == 1: e = cap(q, (0, -s * .5, 0), (0, s * .8, 0), s * .34, s * .26)
                else: e = np.minimum.reduce([L(q * V(1, 1.25, 1) - V(0, s * .75, 0) - s * V(*o) / np.linalg.norm(o)) - s * .19 for o in ((0, 1, .1), (.8, .7, .5), (-.7, .7, .6), (.1, .5, 1), (-.5, .7, -.7))])
                d = np.minimum(d, e)
            return d
        return f
    leaf_ = lambda x, y: np.maximum(np.hypot(x + .022, y) - .036, np.hypot(x - .022, y) - .036)                 # a sprout painted on its brow
    sigil = lambda p: np.maximum(np.maximum(np.abs(skull(p) - .002) - .006, np.minimum.reduce([leaf_(*turn(np.abs(p[..., 0]) - .024, p[..., 1] - .838, .75)), np.maximum(np.abs(p[..., 0]) - .0055, np.abs(p[..., 1] - .785) - .035)])), .05 - p[..., 2])
    B = [("root", None, (0, 0, 0)), ("body", 0, (0, .10, 0)), ("head", 1, (0, .54, 0)), ("arm_l", 1, (.26, .43, .08)), ("arm_r", 1, (-.26, .43, .08)), ("leg_l", 0, (.16, .12, .03)), ("leg_r", 0, (-.16, .12, .03)), ("tail_1", 1, (0, .18, -.22)), ("ear_l", 2, (.24, .85, .02)), ("ear_r", 2, (-.24, .85, .02))]
    limbs = [("arm_", lambda p: np.minimum(arms(p), claws(p) + 9 * (p[..., 1] < .14)), .08, lambda v: (v[:, 1] < .56) * 1. * (v[:, 2] > -.1)), ("leg_", lambda p: np.minimum(legs(p), claws(p)), .08, lambda v: (v[:, 1] < .2) * 1. * (v[:, 2] > -.1)), ("tail_1", tail, .08, lambda v: (v[:, 1] < .32) * (v[:, 2] < -.22) * 1.)]
    G = ((-.40, .08, -.40), (.40, 1.07, .24))
    P = {"skull": (skull, (-.33, .44, -.26), (.33, .97, .34), .009, "head"), "coat": (coat, (-.42, -.01, -.47), (.42, .66, .31), .0098, "skin"), "bib": (bib, (-.22, .06, .03), (.22, .54, .30), .0085, "body"), "ear": (ears, (-.36, .80, -.04), (.36, 1.01, .10), .007, "ear_"), "inner": (inner, (-.33, .83, .03), (.33, .97, .11), .006, "ear_"),
         "mask": (mask, (-.30, .53, -.04), (.30, .97, .32), .0068, "head"), "nose": (nose, (-.06, .62, .26), (.06, .71, .35), .005, "head"), "claws": (claws, (-.42, 0, .2), (.42, .25, .34), .0058, "skin"),
         "soil": (soil, *G, .0098, "skin"), "turf": (turf, *G, .0098, "skin"), "blades": (blades(), None, None, None, "skin"), "petal": (flower(0), (-.3, .3, -.52), (.3, 1.14, .24), .0075, "skin"), "pollen": (flower(1), (-.3, .3, -.52), (.3, 1.14, .24), .0075, "skin")}
    CK = ((-.52, -.005, -.52), (.52, .62, .42)); SH = ((-.49, .44, -.13), (-.20, .72, .20))
    P |= {"cloak": (cloak, *CK, .0085, "body"), "lining": (lining, *CK, .0090, "body"), "cape": (cape_, (-.47, .33, -.48), (.47, .62, .46), .0075, "body"), "hem": (hem, *CK, .0068, "body"), "leafvein": (vein_, (-.47, .33, -.48), (.47, .62, .46), .0055, "body"), "collar": (collar, (-.33, .46, -.35), (.33, .67, .32), .0075, "body"),
          "clasp": (clasp, (-.17, .40, .22), (.17, .54, .38), .0045, "body"), "gem": (gem, (-.04, .42, .28), (.04, .52, .36), .0045, "body"), "bark": (bark, (-.50, .32, -.17), (-.12, .66, .23), .0065, "body"), "cap": (shroom(0), *SH, .0050, "body"), "stalk": (shroom(1), *SH, .0050, "body"), "dot": (shroom(2), *SH, .0042, "body"), "sigil": (sigil, (-.07, .70, .05), (.07, .90, .32), .0042, "head")}
    look = dict(eye=(.128, .715, .054, .062), iris=((60, 90, 40), (214, 226, 90)), ink=(38, 26, 30), lid=((92, 78, 84, 255), .30), tilt=-.006, cheek=(.226, .608, (255, 158, 146)), mouth=(.612, "cat"), fang=(.018,), grin=.034)
    build("sodger", B, P, dict(core=core, limbs=limbs, neck=(.46, .60)), (skull, (-.27, .27), (.53, .81), look, "head", .0095))

if __name__ == "__main__":
    for n in sys.argv[1:] or ("filamoth", "sodger"): globals()[n]()

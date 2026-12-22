"""Sculpts Filamoth, Bottlenewt, Sodger and Tinhorn into godot/showcase/<name>.glb with a face sheet each.
Usage: python tools/sculpt/monsters.py [name ...]
"""
import pathlib, sys
import numpy as np
from sculpt import *
from face import patch, sheet
from eyes import styled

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
        made[k] = f if isinstance(f, tuple) else mesh(f, lo, hi, h); bind[k] = bone
    head, x, y, look, bone, off = face; made["face"] = patch(head, x, y, 40, 28, off, look.get("depth", (0, .7))); bind["face"] = bone
    def weights(part, v):
        W = np.zeros((len(v), len(bones)), np.float32); b = bind[part]
        def put(bone, amount):
            if bone.endswith("_"):
                l = ss(-.02, .02, v[:, 0]); W[:, names.index(bone + "l")] += amount * l; W[:, names.index(bone + "r")] += amount * (1 - l)
            else: W[:, names.index(bone)] += amount
        if b != "skin": put(b, np.ones(len(v), np.float32))
        else:
            rest = np.ones(len(v), np.float32); c = skin["core"](v)
            for bone, limb, k, mask in skin["limbs"]:
                a = rest * np.clip(.5 + (c - limb(v) - k * .3) / k, 0, 1) * mask(v); put(bone, a); rest = rest - a
            lo, hi = skin["neck"]; h = ss(lo, hi, v[:, 1]); put("head", rest * h); put("body", rest * (1 - h))
        o = np.argsort(-W, 1)[:, :4]; w = np.take_along_axis(W, o, 1); return o.astype(np.uint8), (w / w.sum(1, keepdims=True)).astype(np.float32)
    write_glb(OUT / f"{name}.glb", name.capitalize(), made, bones, weights); sheet(x, y, styled(name, look)).save(OUT / f"{name}_face.png")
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

# ---- Bottlenewt: a newt that carries its pond in a corked bottle -------
def bottlenewt():
    head = lambda p: smin(ell(p, (0, .60, .06), (.325, .205, .235)), ell(p, (0, .54, .16), (.225, .115, .165)), .06)
    torso = lambda p: ell(p, (0, .285, .02), (.205, .225, .19)); core = lambda p: smin(head(p), torso(p), .08)
    arms = lambda p: cap(sx(p), (.17, .36, .08), (.285, .25, .17), .048, .058)
    legs = lambda p: smin(ell(sx(p), (.135, .07, .08), (.085, .065, .125)), cap(sx(p), (.12, .10, .02), (.12, .2, 0), .075), .05)
    T = [(0, .17, -.10), (.12, .11, -.30), (.34, .13, -.38), (.52, .27, -.34), (.56, .43, -.30)]
    tail = lambda p: chain(p, T, [.125, .10, .075, .05, .022], .04)
    def toes(p):
        q = sx(p); d = None
        for dx in (-.05, 0, .05):
            c = cap(q, (.135 + dx * .7, .045, .15), (.135 + dx, .036, .205 - abs(dx) * .4), .030, .024); d = c if d is None else smin(d, c, .008)
        for dy in (-.8, 0, .8): d = np.minimum(d, cap(q, (.285, .25, .17), (.285 + .055 * np.cos(dy - .6), .25 + .055 * np.sin(dy - .6), .20), .026, .021))
        return d
    def body(p):
        d = smin(core(p), tail(p), .07); d = smin(d, arms(p), .035); d = smin(d, legs(p), .035); d = smin(d, toes(p), .015)
        for m in (-1, 1): d = smin(d, ell(p, (m * .17, .755, .10), (.095, .065, .085)), .05)
        return d
    def fin(p):
        ridge = chain(p + V(0, .075, 0) * -1, T, [.01, .05, .085, .085, .03], .05); z = chain(p * V(1, .12, 1) + V(0, .19, 0) * 1.0, [(a, .19 + b * .12, c) for a, b, c in T], [.012] * 5, .01)
        return smax(ridge, z, .012)
    def belly(p):
        q = p - V(0, .30, 0); return smax(core(p) - .006, np.hypot(q[..., 0] / .150, q[..., 1] / .19) * .15 - .15 - 0 * p[..., 2] + 9 * (p[..., 2] < 0), .008)
    def gills(p):
        q = sx(p); d = np.full(p.shape[:-1], 9., np.float32)
        for (a, b, c) in (((.27, .72, .0), (.40, .87, -.03), (.50, .90, -.04)), ((.31, .63, .0), (.47, .69, -.03), (.57, .665, -.04)), ((.29, .54, .0), (.43, .51, -.03), (.50, .45, -.04))):
            d = np.minimum(d, chain(q, [a, b, c], [.036, .027, .012])); A, C = V(*b), V(*c); ax = C - V(*a); ax /= L(ax); nrm = V(-ax[1], ax[0], 0)
            for t in np.linspace(.15, 1, 7):
                o = V(*a) * (1 - t) + C * t if t < 0 else (V(*a) * (1 - 2 * t) + A * 2 * t if t < .5 else A * (2 - 2 * t) + C * (2 * t - 1)); l = .062 * np.sin(np.pi * (.2 + .7 * t))
                for s in (-1, 1): d = smin(d, cap(q, o, o + (nrm * s + ax * .6) * l, .013, .008), .008)
        return d
    # the bottle leans back a little and rides on its shoulders
    def tip(p): y, z = turn(p[..., 1] - .50, p[..., 2] + .30, -.16); return np.stack([p[..., 0], y, z], -1)
    def flask(p, r): q = tip(p); return smin(smin(disc(q, .0, .48, r, .07), ell(q, (0, .48, 0), (r, .13, r)), .03), disc(q, .54, .78, r * .38, .01), .06)
    glass = lambda p: np.minimum(flask(p, .250), ring(tip(p), .775, .097, .020))
    water = lambda p: smax(flask(p, .226), tip(p)[..., 1] - .445 - .010 * np.sin(p[..., 0] * 24), .01)
    cork = lambda p: disc(tip(p), .74, .885, .079, .016)
    def fish(p):
        q = tip(p) - V(-.075, .365, .150); return smin(ell(q, (0, 0, 0), (.066, .046, .028)), smax(ell(q, (.085, 0, 0), (.040, .050, .012)), -(np.hypot(q[..., 0] - .135, q[..., 1]) - .026), .008), .018)
    def weed(p):
        q = tip(p); d = np.full(p.shape[:-1], 9., np.float32)
        for x, z, h, a in ((.12, .09, .38, 0), (.06, .13, .30, 2), (-.15, .03, .36, 4), (.16, .0, .30, 1)):
            t = np.clip((q[..., 1] - .03) / h, 0, 1); d = np.minimum(d, L(q - np.stack([x + .022 * np.sin(t * 7 + a), .03 + t * h, z + 0 * t], -1)) - .014 * (1.2 - t))
        return d
    lily = lambda p: (lambda q: np.maximum(smax(np.hypot(q[..., 0] - .06, q[..., 2] - .06) - .075, np.abs(q[..., 1] - .455) - .008, .006), .3 * (.35 - np.abs(np.arctan2(q[..., 0] - .06, q[..., 2] - .06) - 1.0))))(tip(p))
    def strap(p):
        q = sx(p); e = np.abs(q[..., 0] - .115 - .10 * np.clip(p[..., 1] - .30, 0, 1)) - .021; return smax(smax(shell(core(p) - .006, .010), e, .008), np.abs(p[..., 1] - .30) - .16, .01)
    def cradle(p):                                  # leather cup that holds the bottle, buckled to the harness
        q = tip(p); d = smax(disc(q, -.025, .085, .272, .05), -disc(q, .0, .3, .252, .05), .006); d = np.minimum(d, ring(q, .085, .262, .014))
        d = smin(d, chain(p, [(0, .30, -.13), (0, .40, -.22), (0, .47, -.30)], [.085, .075, .10]), .04)
        return np.minimum(d, chain(sx(p), [(.16, .44, -.04), (.17, .47, -.14), (.15, .52, -.22)], [.022, .022, .022]))
    B = [("root", None, (0, 0, 0)), ("body", 0, (0, .15, 0)), ("head", 1, (0, .44, .02)), ("arm_l", 1, (.17, .36, .08)), ("arm_r", 1, (-.17, .36, .08)), ("leg_l", 0, (.12, .16, .02)), ("leg_r", 0, (-.12, .16, .02)),
         ("tail_1", 1, T[0]), ("tail_2", 7, T[2]), ("gill_l", 2, (.28, .63, 0)), ("gill_r", 2, (-.28, .63, 0)), ("pack", 1, (0, .34, -.18))]
    J = ((-.28, .44, -.62), (.28, 1.33, .02))
    limbs = [("arm_", lambda p: np.minimum(arms(p), toes(p) + 9 * (p[..., 1] < .15)), .06, always), ("leg_", lambda p: np.minimum(legs(p), toes(p)), .07, lambda v: (v[:, 1] < .24) * 1.), ("tail_2", lambda p: chain(p, T[2:], [.075, .05, .022], .04), .10, always), ("tail_1", tail, .10, lambda v: (v[:, 2] < -.06) * 1.)]
    P = {"skin": (body, (-.40, -.01, -.50), (.64, .86, .34), .0098, "skin"), "belly": (belly, (-.17, .09, 0), (.17, .47, .30), .008, "body"), "fin": (fin, (-.05, .10, -.46), (.66, .66, -.14), .008, "tail_2"),
         "gill": (gills, (-.64, .36, -.10), (.64, 1.0, .06), .0078, "gill_"), "glass": (glass, *J, .010, "pack"), "water": (water, (-.25, .46, -.60), (.25, 1.0, .0), .010, "pack"), "cork": (cork, (-.10, 1.18, -.58), (.10, 1.44, -.30), .008, "pack"),
         "fish": (fish, (-.18, .76, -.32), (.10, 1.0, -.08), .0055, "pack"), "weed": (weed, (-.22, .48, -.5), (.24, 1.0, -.05), .006, "pack"), "lily": (lily, (-.1, .88, -.48), (.2, 1.06, -.16), .006, "pack"), "cradle": (cradle, (-.30, .20, -.62), (.30, .66, .03), .0075, "pack"), "strap": (strap, (-.22, .12, .0), (.22, .48, .28), .007, "body")}
    look = dict(eye=(.178, .640, .060, .072), iris=((20, 70, 120), (150, 240, 190)), ink=(24, 36, 66), pupil="bar", cheek=(.225, .535, (255, 140, 160)), mouth=(.545, "wide"), grin=.055)
    build("bottlenewt", B, P, dict(core=core, limbs=limbs, neck=(.36, .52)), (body, (-.29, .29), (.44, .735), look, "head", .004))

# ---- Sodger: a badger with a living lawn on its back -------------------
def sodger():
    skull = lambda p: smin(ell(p, (0, .70, .02), (.300, .235, .245)), ell(p, (0, .625, .205), (.125, .085, .110)), .07)
    torso = lambda p: ell(p, (0, .33, 0), (.315, .30, .275)); core = lambda p: smin(skull(p), torso(p), .06)
    arms = lambda p: cap(sx(p), (.26, .43, .08), (.315, .25, .19), .072, .080)
    legs = lambda p: ell(sx(p), (.165, .065, .13), (.110, .070, .155))
    tail = lambda p: cap(p, (0, .18, -.24), (0, .25, -.40), .085, .045)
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
    def cape(p, t, cut):                            # one lawn over the crown and all down the back
        hood = np.maximum(.868 - p[..., 1] + .9 * np.clip(-p[..., 2], 0, .28) * 1.0, p[..., 2] - .17); back = np.maximum(p[..., 2] + .055 + .10 * np.abs(p[..., 0]), .17 - p[..., 1])
        return smax(core(p) - t, np.minimum(hood, back) + cut + edge(p, 1), .03)
    soil = lambda p: smax(cape(p, .040, 0), -(core(p) + .01), .005)
    turf = lambda p: smax(cape(p, .072, .014), -(core(p) - .030), .008)
    def blades():
        rng = np.random.default_rng(4); v, n, t = mesh(turf, (-.38, .1, -.36), (.38, 1.04, .22), .02); out = n[:, 1] * .7 - n[:, 2] * .8 + .25; pick = rng.permutation(np.flatnonzero((core(v) > .066) & (out > .25)))[:900]
        vs, ns, ts, us = [], [], [], []
        for i in pick:
            o, m = v[i] - n[i] * .012, n[i]; up = m * .75 + V(0, .55 if m[1] > .1 else -.12, 0) + rng.normal(0, .22, 3); up /= L(up); s = np.cross(up, rng.normal(size=3)); s /= L(s); h = rng.uniform(.06, .125); w = .0105; b = len(vs) * 5
            vs.append([o - s * w, o + s * w, o + up * h * .55 - s * w * .7, o + up * h * .55 + s * w * .7, o + up * h + m * h * .12]); ns.append([m] * 5); us.append([[0, 0], [0, 0], [0, .03], [0, .03], [0, .12]]); ts += [[b, b + 1, b + 3], [b, b + 3, b + 2], [b + 2, b + 3, b + 4]]
        return tuple(np.array(a, dt).reshape(-1, c) for a, dt, c in ((vs, np.float32, 3), (ns, np.float32, 3), (ts, np.int64, 3), (us, np.float32, 2)))
    spots = [(.10, 1.0, .10), (-.17, .97, .04), (-.02, 1.03, -.08), (.20, .66, -.26), (-.16, .50, -.32), (.05, .40, -.36)]
    def flower(k):
        def f(p):
            d = np.full(p.shape[:-1], 9., np.float32)
            for i, c in enumerate(spots):
                c = V(*c); e = .004; g = np.array([core((c + V(*(e * (np.arange(3) == a))))[None])[0] - core((c - V(*(e * (np.arange(3) == a))))[None])[0] for a in range(3)]); g /= L(g); o = c - g * (core(c[None])[0] - .125); s = np.cross(g, V(0, .3, 1)); s /= L(s); u = np.cross(g, s)
                q = p - o.astype(np.float32); z = q @ g.astype(np.float32); x, y = q @ s.astype(np.float32), q @ u.astype(np.float32); r = np.hypot(x, y); a = np.arctan2(y, x)
                d = np.minimum(d, L(q) - .021 if k else smax(r - .036 - .018 * np.cos(a * 6), np.abs(z - r * .15) - .008, .006))
            return d
        return f
    B = [("root", None, (0, 0, 0)), ("body", 0, (0, .10, 0)), ("head", 1, (0, .54, 0)), ("arm_l", 1, (.26, .43, .08)), ("arm_r", 1, (-.26, .43, .08)), ("leg_l", 0, (.16, .12, .03)), ("leg_r", 0, (-.16, .12, .03)), ("tail_1", 1, (0, .18, -.22)), ("ear_l", 2, (.24, .85, .02)), ("ear_r", 2, (-.24, .85, .02))]
    limbs = [("arm_", lambda p: np.minimum(arms(p), claws(p) + 9 * (p[..., 1] < .14)), .08, lambda v: (v[:, 1] < .56) * 1. * (v[:, 2] > -.1)), ("leg_", lambda p: np.minimum(legs(p), claws(p)), .08, lambda v: (v[:, 1] < .2) * 1. * (v[:, 2] > -.1)), ("tail_1", tail, .08, lambda v: (v[:, 1] < .32) * (v[:, 2] < -.22) * 1.)]
    G = ((-.40, .08, -.40), (.40, 1.07, .24))
    P = {"skull": (skull, (-.33, .44, -.26), (.33, .97, .34), .009, "head"), "coat": (coat, (-.42, -.01, -.47), (.42, .66, .31), .0098, "skin"), "bib": (bib, (-.22, .06, .03), (.22, .54, .30), .0085, "body"), "ear": (ears, (-.36, .80, -.04), (.36, 1.01, .10), .007, "ear_"), "inner": (inner, (-.33, .83, .03), (.33, .97, .11), .006, "ear_"),
         "mask": (mask, (-.30, .53, -.04), (.30, .97, .32), .0068, "head"), "nose": (nose, (-.06, .62, .26), (.06, .71, .35), .005, "head"), "claws": (claws, (-.42, 0, .2), (.42, .25, .34), .0058, "skin"),
         "soil": (soil, *G, .0098, "skin"), "turf": (turf, *G, .0098, "skin"), "blades": (blades(), None, None, None, "skin"), "petal": (flower(0), (-.3, .3, -.52), (.3, 1.14, .24), .0075, "skin"), "pollen": (flower(1), (-.3, .3, -.52), (.3, 1.14, .24), .0075, "skin")}
    look = dict(eye=(.128, .715, .054, .062), iris=((60, 90, 40), (214, 226, 90)), ink=(38, 26, 30), lid=((92, 78, 84, 255), .30), tilt=-.006, cheek=(.226, .608, (255, 158, 146)), mouth=(.612, "cat"), fang=(.018,), grin=.034)
    build("sodger", B, P, dict(core=core, limbs=limbs, neck=(.46, .60)), (skull, (-.27, .27), (.53, .81), look, "head", .0095))

# ---- Tinhorn: a rhinoceros beetle that has moved into a tin can --------
def tinhorn():
    head = lambda p: ell(p, (0, .80, .03), (.270, .215, .235))
    def horn(p):
        d = chain(p, [(0, .93, .14), (0, 1.03, .27), (0, 1.13, .345), (0, 1.22, .35)], [.092, .062, .048, .044], .03)
        for m in (-1, 1): d = smin(d, chain(p, [(0, 1.21, .35), (m * .095, 1.27, .335), (m * .155, 1.37, .315), (m * .135, 1.44, .32)], [.044, .036, .025, .008], .02), .025)
        return smin(d, cap(p, (0, .985, -.06), (0, 1.09, -.02), .050, .012), .03)
    shellhead = lambda p: smin(head(p), smin(horn(p), ell(p, (0, .92, .13), (.12, .06, .10)), .04), .05)
    neck = lambda p: ell(p, (0, .60, 0), (.20, .14, .20))
    can = lambda p: (np.hypot(p[..., 0], p[..., 2]) - .275 - .0055 * np.cos(p[..., 1] * 130) * (np.abs(p[..., 1] - .37) > .135))
    def tin(p):
        d = smax(np.abs(can(p) + .008) - .009, np.abs(p[..., 1] - .37) - .235, .006); d = np.minimum(d, np.minimum(ring(p, .137, .276, .017), ring(p, .603, .276, .017)))
        for a, b in ((.5, .33), (-.5, .33)): d = smax(d, -(L(p - V(np.sin(a * 2.6) * .275, b + .10, np.cos(a * 2.6) * .275)) - .068), .008)
        return np.minimum(d, np.maximum(np.hypot(p[..., 0], p[..., 2]) - .27, np.abs(p[..., 1] - .145) - .008))
    def lid(p):                                     # bent open behind the head, with a torn edge
        y, z = turn(p[..., 1] - .62, p[..., 2] + .285, .20); r = np.hypot(p[..., 0], y - .27); a = np.arctan2(p[..., 0], y - .27)
        d = smax(r - .262 - .016 * np.abs(((a * 13 / np.pi) % 2) - 1), np.abs(z + .006 * np.cos(r * 62) * (r < .22)) - .009, .005); return np.minimum(d, np.maximum(np.abs(p[..., 0]) - .07, np.maximum(np.abs(y) - .035, np.abs(z) - .010)))
    arms = lambda p: chain(sx(p), [(.25, .43, .09), (.36, .40, .15), (.385, .30, .22)], [.043, .046, .050])
    legs = lambda p: smin(cap(sx(p), (.12, .16, .02), (.135, .06, .06), .055, .055), ell(sx(p), (.14, .042, .09), (.072, .046, .105)), .03)
    def limbs(p):
        d = np.minimum(arms(p), legs(p)); q = sx(p)
        for s in (-1, 1): d = smin(d, cap(q, (.385, .28, .23), (.385 + s * .045, .215, .27), .026, .010), .012)
        return d
    def label(n=96, y=(.245, .495)):
        a = np.linspace(-np.pi, np.pi, n); r = .2835; v, m, uv = [], [], []
        for j, h in enumerate(np.linspace(*y, 5)): v.append(np.column_stack([np.sin(a) * r, 0 * a + h, np.cos(a) * r])); m.append(np.column_stack([np.sin(a), 0 * a, np.cos(a)])); uv.append(np.column_stack([a / (2 * np.pi) + .5, 0 * a + 1 - j / 4]))
        i = (np.arange(4)[:, None] * n + np.arange(n - 1)).ravel(); return np.concatenate(v).astype(np.float32), np.concatenate(m).astype(np.float32), np.concatenate([np.stack([i, i + 1, i + n + 1], 1), np.stack([i, i + n + 1, i + n], 1)]), np.concatenate(uv).astype(np.float32)
    from PIL import Image, ImageDraw
    im = Image.new("RGBA", (2048, 304), (206, 60, 52, 255)); d = ImageDraw.Draw(im); rng = np.random.default_rng(2)
    for y0, y1, c in ((0, 26, (246, 226, 176)), (278, 304, (246, 226, 176)), (34, 42, (246, 226, 176)), (262, 270, (246, 226, 176))): d.rectangle([0, y0, 2048, y1], fill=c)
    for cx in (1024, 0, 2048):
        for k in range(24):
            a = k * np.pi / 12; d.polygon([(cx + 420 * np.cos(a - .06), 152 + 420 * np.sin(a - .06)), (cx + 420 * np.cos(a + .06), 152 + 420 * np.sin(a + .06)), (cx, 152)], fill=(228, 92, 62, 255)) if abs(np.cos(a)) > .25 else None
        d.ellipse([cx - 98, 54, cx + 98, 250], fill=(246, 226, 176)); d.ellipse([cx - 74, 88, cx + 66, 232], fill=(250, 178, 60)); d.ellipse([cx - 52, 104, cx - 8, 144], fill=(255, 226, 130)); d.polygon([(cx - 4, 92), (cx + 62, 58), (cx + 48, 100)], fill=(94, 150, 74)); d.line([cx - 4, 96, cx - 14, 66], fill=(110, 70, 40), width=9)
    for _ in range(26):
        x, y, s = rng.uniform(0, 2048), rng.choice([0, 304]), rng.uniform(8, 26); d.polygon([(x + s * np.cos(t) * 1.6, y + s * np.sin(t)) for t in np.sort(rng.uniform(0, 6.3, 9))], fill=(178, 172, 164))
    im.save(OUT / "tinhorn_label.png")
    B = [("root", None, (0, 0, 0)), ("body", 0, (0, .13, 0)), ("head", 1, (0, .62, 0)), ("arm_l", 1, (.25, .43, .09)), ("arm_r", 1, (-.25, .43, .09)), ("leg_l", 0, (.12, .15, .02)), ("leg_r", 0, (-.12, .15, .02)), ("lid", 1, (0, .62, -.285))]
    P = {"beetle": (shellhead, (-.30, .56, -.23), (.30, 1.49, .43), .0095, "head"), "neck": (neck, (-.23, .5, -.23), (.23, .76, .23), .012, "head"), "tin": (tin, (-.31, .10, -.31), (.31, .64, .31), .0075, "body"), "lid": (lid, (-.30, .56, -.46), (.30, 1.20, -.12), .0068, "lid"),
         "label": (label(), None, None, None, "body"), "limb": (limbs, (-.46, -.01, -.06), (.46, .50, .30), .008, "skin"), "bolt": (lambda p: L(sx(p) - V(.236, .905, .06)) - .030, (-.28, .86, .02), (.28, .95, .10), .006, "head")}
    look = dict(eye=(.122, .795, .058, .070), iris=((170, 40, 60), (255, 200, 80)), ink=(40, 18, 44), brow=((52, 24, 58), .887, .017, .021), cheek=(.200, .718, (236, 110, 140)), mouth=(.708, "smirk"), fang=(-.030,), grin=.036)
    build("tinhorn", B, P, dict(core=lambda v: np.full(len(v), .5, np.float32), limbs=[("leg_", legs, .05, lambda v: (np.abs(v[:, 0]) < .25) * 1.), ("arm_", arms, .05, always)], neck=(.6, .7)), (shellhead, (-.24, .24), (.655, .925), look, "head", .004))

if __name__ == "__main__":
    for n in sys.argv[1:] or ("filamoth", "bottlenewt", "sodger", "tinhorn"): globals()[n]()

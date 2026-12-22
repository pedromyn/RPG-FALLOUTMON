"""Sculpts eight monsters from folklore, two for each region, into godot/showcase/<name>.glb with a face sheet each.
Village: Penghewn (Penghou, China) and Cucalma (Cuca, Brazil). Road to the seaside: Curumico (Curupira, Brazil) and Dorotaro (Dorotabo, Japan).
Seaside town: Botolero (Boto, Brazil) and Amabrella (Amabie, Japan). Railway town: Mulanterna (Mula sem cabeca, Brazil) and Semafang (Bifang, China).
And two ideas of the owner: Smilastic, a blob with an elastic arm, and Cubanana, a cube that throws bananas.
Usage: python tools/sculpt/regions.py [name ...]      (needs numpy, scipy, pillow and fast-simplification)
"""
import sys
from kilnip import locks, limbs_skin
from myths import dots, unit
from seaside import *

DEJAVU = "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"
r2 = lambda p, k=1.: np.hypot(p[..., 0], p[..., 2] * k)
ang = lambda p: np.arctan2(p[..., 0], p[..., 2])
def turned(p, ys, rs, k=1.):
    """A shape turned on a lathe: its radius rs at each height ys. k above 1 flattens it from front to back."""
    y = p[..., 1]; d = (r2(p, k) - np.interp(y, ys, rs)) * .86; return smax(d, np.maximum(ys[0] - y, y - ys[-1]), .012).astype(np.float32)
def leaf(p, pts, w, side=(1., 0, 0), t=.009):
    q = smooth(pts, 5); k = np.linspace(0, 1, len(q)); return tape(p, q, (w * np.sin(np.pi * np.clip(k, .02, 1) ** .75) ** .8 + .002).tolist(), side) - t
def vein(p, pts, side=(1., 0, 0), t=.013): q = smooth(pts, 5)[1:-3]; return tape(p, q, [.005] * len(q), side) - t
def grin(f, y, r, w=.0045, z=.1, t=.006): return lambda p: np.maximum(np.abs(np.hypot(np.abs(p[..., 0]) - r, p[..., 1] - y) - r) + 9 * (p[..., 1] > y) - w, np.abs(f(p)) - t + 9 * (p[..., 2] < z))
def glyph(text, size, font, bold=4, px=400):
    """Like newcomers.glyph, with px as the font size, so that a whole word fits on the sheet."""
    n = 400; im = Image.new("L", (n * 2, n * 2)); d = ImageDraw.Draw(im); d.text((n, n), text, font=ImageFont.truetype(font, px), fill=255, anchor="mm", stroke_width=bold)
    a = np.asarray(im) > 127; r = np.argwhere(a); mid = (r.min(0) + r.max(0)) / 2; k = size / (r.max(0) - r.min(0))[0]; sd = (edt(~a) - edt(a)).astype(np.float32) * k
    def f(u, v): i, j = (np.clip(np.round(c).astype(int), 0, n * 2 - 1) for c in (mid[0] - v / k, mid[1] + u / k)); return sd[i, j]
    return f
def along(p, a, b):
    """How far along the line from a to b, and how far from it."""
    a, b = V(*a), V(*b); u = (b - a) / np.linalg.norm(b - a); s = (p - a) @ u; return s, L(p - a - s[..., None] * u)
def rod(p, a, b, r, rnd=.006): s, d = along(p, a, b); n = float(np.linalg.norm(V(*b) - V(*a))); return smax(d - r, np.maximum(-s, s - n), rnd)
def star(x, y, r, n=5, deep=.42):
    a = np.arctan2(x, y); k = np.abs(((a * n / (2 * np.pi)) % 1) - .5) * 2; return (np.hypot(x, y) - r * (deep + (1 - deep) * k ** 1.3)) * .7
def bone_of(*l): return [(n, i, tuple(map(float, c))) for n, i, c in l]
BASE = lambda hip, neck, sh, leg: [("root", None, (0, 0, 0)), ("body", 0, (0, hip, 0)), ("head", 1, (0, neck, 0)), ("arm_l", 1, sh), ("arm_r", 1, (-sh[0], *sh[1:])), ("leg_l", 0, leg), ("leg_r", 0, (-leg[0], *leg[1:]))]

# ---- Penghewn: the spirit of a camphor tree. Somebody cut the tree down, so it became a carpenter ---
def penghewn():
    bark = lambda p, c=0.: .012 * np.abs(np.sin(ang(p) * 8 + 1.2 * np.sin(p[..., 1] * 11 + c))) + .004 * np.sin(p[..., 1] * 60 + ang(p) * 5)
    trunk0 = lambda p: turned(p, [.17, .26, .40, .62, .82, .90], [.27, .275, .255, .235, .200, .14], 1.08)
    trunk = lambda p: trunk0(p) - bark(p)
    crown = lambda p: p[..., 1] - 1.205 + .10 * p[..., 0]
    skull = lambda p: smax(smin(ell(p, (0, 1.045, .0), (.262, .235, .225)), ell(sx(p), (.10, .975, .06), (.13, .10, .14)), .05), crown(p), .02)
    muzzle = lambda p: smin(ell(p, (0, .955, .235), (.115, .078, .120)), ell(p, (0, 1.0, .17), (.07, .07, .10)), .04)
    head0 = lambda p: smin(skull(p), muzzle(p), .035)
    front = lambda p: np.maximum(np.hypot(p[..., 0] / .205, (p[..., 1] - 1.02) / .165) - 1, 0) * .15 + np.where(p[..., 2] < .02, 9., 0.)
    def head(p): return head0(p) - bark(p, 2) * ss(0, .05, np.hypot(p[..., 0] / .205, (p[..., 1] - 1.02) / .165) - 1 + (p[..., 2] < 0) * 1.) * (p[..., 1] < 1.19)
    mask = lambda p: np.maximum(np.abs(head0(p)) - .007, front(p) - .003)
    top = lambda p: np.maximum(np.abs(crown(p)) - .010, np.hypot(p[..., 0], p[..., 2] * 1.12) - .168)
    rr = lambda p: np.hypot(p[..., 0] + .02, (p[..., 2] - .01) * 1.12) + .006 * np.sin(ang(p) * 3)
    rings = lambda p: np.maximum(np.abs(crown(p)) - .0135, np.abs(((rr(p) / .036) % 1) - .5) * .036 - .0055 + 9 * (rr(p) > .150))
    belly0 = lambda p: np.hypot(p[..., 0] / .150, (p[..., 1] - .63) / .145) + np.where(p[..., 2] < 0, 9., 0)
    belly = lambda p: np.maximum(np.abs(trunk0(p) - .012) - .009, (belly0(p) - 1) * .14)
    rings_b = lambda p: np.maximum(np.abs(trunk0(p) - .012) - .012, np.maximum(np.abs(((belly0(p) / .27 + .02 * np.sin(p[..., 1] * 40)) % 1) - .5) * .036 - .0055, (belly0(p) - .93) * .14))
    EL = [(.215, 1.10, -.05), (.330, 1.145, -.03), (.420, 1.03, .03), (.425, .86, .06)]; ears = lambda p: leaf(sx(p), EL, .110, (.80, .2, .60), .011); earv = lambda p: vein(sx(p), EL, (.80, .2, .60), .015)
    nose = lambda p: smin(ell(p, (0, 1.005, .325), (.042, .028, .026)), ell(p, (0, .985, .33), (.018, .020, .018)), .012)
    # shavings for a ruff
    CU = []
    for i in range(13):
        a = i * 2 * np.pi / 13 + .1; o, s = V(np.sin(a), 0, np.cos(a)), V(np.cos(a), 0, -np.sin(a)); c = o * .205 + V(0, .835 + .012 * (i % 2), 0); t = np.linspace(0, 3.6 * np.pi, 15); r = .062 - .044 * t / t[-1]
        CU.append(([tuple(map(float, c + o * (rr_ * np.sin(tt)) + V(0, rr_ * np.cos(tt), 0) + s * .010 * tt / 6)) for tt, rr_ in zip(t, r)], tuple(map(float, s)), c))
    def curls(p):
        d = FAR(p)
        for q, s, c in CU:
            near = L(p - c) < .12
            if near.any(): d[near] = np.minimum(d[near], tape(p[near], q, [.034] * len(q), s) - .0065)
        return d
    AL, AR = [(.20, .74, .02), (.345, .60, .05), (.330, .50, .20)], [(-.20, .74, .02), (-.375, .67, .08), (-.385, .78, .23)]
    arms = lambda p: np.minimum(chain(p, AL, [.062, .054, .056], .02), chain(p, AR, [.062, .054, .056], .02)) - .006 * np.abs(np.sin(p[..., 1] * 45 + p[..., 0] * 30))
    HL, HR = V(.328, .485, .235), V(-.386, .815, .265)
    paws = lambda p: np.minimum.reduce([smin(L(p - h) - .070, dots([(tuple(h + V(dx, .0, .052)), .032) for dx in (-.042, 0, .042)])(p), .02) for h in (HL, HR)])
    def legs(p):
        q = sx(p); d = cap(q, (.125, .24, .0), (.140, .08, .01), .088, .080)
        for a, l in ((-.35, .20), (.25, .24), (.85, .20), (2.4, .15)): d = smin(d, chain(q, [(.140, .07, .01), (.14 + l * .6 * np.sin(a), .055, .01 + l * .6 * np.cos(a)), (.14 + l * np.sin(a), .022, .01 + l * np.cos(a))], [.062, .042, .018], .02), .03)
        return smax(d, .002 - p[..., 1], .01) - .004 * np.abs(np.sin(q[..., 1] * 50))
    ap = lambda p: smax(np.abs(trunk0(p) - .034 - .05 * np.clip(.42 - p[..., 1], 0, .3)) - .011, np.maximum(np.abs(ang(p)) * .27 - .33 + .02 * (p[..., 1] > .4), np.maximum(p[..., 1] - .475, .185 + .01 * np.sin(ang(p) * 9) - p[..., 1])), .008)
    pocket = lambda p: np.maximum(np.abs(trunk0(p) - .056 - .05 * np.clip(.42 - p[..., 1], 0, .3)) - .010, np.maximum(np.abs(np.abs(p[..., 0]) - .098) - .076, np.abs(p[..., 1] - .315) - .062) + np.where(p[..., 2] < 0, 9., 0))
    belt = lambda p: np.minimum(np.abs(np.hypot(trunk0(p) - .045, p[..., 1] - .480)) - .021 + .006 * np.sin(ang(p) * 34 + p[..., 1] * 90), np.minimum(ell(p, (.02, .48, -.30), (.05, .04, .035)), 9.))
    rule = lambda p: np.minimum(block(tilt(p, (.075, .40, .335), 0, .12), (0, 0, 0), (.019, .085, .010), .004), block(tilt(p, (.122, .39, .322), 0, -.10), (0, 0, 0), (.017, .075, .010), .004))
    chis = lambda p: rod(p, (-.09, .36, .335), (-.105, .455, .345), .021, .01)
    # the tail it never had: a hand saw tied on with rope
    A, U = V(0, .50, -.33), unit(0, .62, -.78); N = V(0, U[2], -U[1])
    def saw(p):
        q = p - A; s, n = q @ U, q @ N; w = .100 - .055 * np.clip(s / .72, 0, 1); tooth = np.abs(((s / .044) % 1) - .5) * .044
        return np.maximum.reduce([np.abs(q[..., 0]) - .008, n - w * .9, -n - w + tooth, .02 - s, s - .72 - .3 * n]) * .85
    def grip(p):
        q = p - A; s, n = q @ U, q @ N; d = smax(np.abs(s + .055) - .092, np.abs(n) - .098, .03); return smax(smax(d, -(np.hypot(s + .062, n * .62) - .038), .012), np.abs(q[..., 0]) - .026, .014)
    studs = lambda p: np.minimum.reduce([np.maximum(L((p - A - U * a - N * b) * V(0, 1, 1)) - .012, np.abs(p[..., 0]) - .031) for a, b in ((.0, .05), (.0, -.05), (.025, .0))])
    PA, PB = (.275, 1.225, -.13), (.225, 1.13, .235); pen = lambda p: rod(p, PA, PB, .021, .003); rub = lambda p: rod(p, (.2825, 1.24, -.185), PA, .022, .006)
    tip = lambda p: cap(p, PB, (.216, 1.112, .300), .019, .004); lead = lambda p: cap(p, (.2185, 1.117, .285), (.215, 1.110, .310), .0085, .003)
    sprig = lambda p: rope(p, [(.03, 1.19, -.03), (.045, 1.28, -.03), (.02, 1.37, -.01)], [.017, .013, .007], .005)
    SP = [([(.04, 1.29, -.03), (.12, 1.37, -.01), (.22, 1.375, .02)], .050), ([(.035, 1.33, -.02), (-.06, 1.42, .0), (-.16, 1.41, .03)], .048), ([(.02, 1.36, -.01), (.03, 1.46, .01), (.01, 1.56, .05)], .046)]
    leaves = lambda p: np.minimum.reduce([leaf(p, q, w, (.1, -.3, 1.), .008) for q, w in SP]); lv = lambda p: np.minimum.reduce([vein(p, q, (.1, -.3, 1.), .011) for q, w in SP])
    berry = dots([((.078, 1.275, -.005), .024), ((.045, 1.247, .006), .022), ((.008, 1.285, -.004), .021)])
    MH = V(-.392, 1.10, .300); mal = lambda p: smax(np.maximum(np.hypot(p[..., 1] - MH[1], (p[..., 2] - MH[2])) - .098 + .5 * np.clip(np.abs(p[..., 0] - MH[0]) - .06, 0, 1), np.abs(p[..., 0] - MH[0]) - .150), -L(p - MH), .012)
    hoops = lambda p: np.maximum(np.abs(np.hypot(p[..., 1] - MH[1], p[..., 2] - MH[2]) - .096) - .012, np.abs(np.abs(p[..., 0] - MH[0]) - .086) - .015); haft = lambda p: rod(p, (-.383, .70, .255), (-.392, 1.215, .302), .021, .008)
    B = BASE(.25, .86, (.20, .74, .02), (.125, .24, 0)) + [("tail_1", 1, tuple(map(float, A))), ("sprig", 2, (.03, 1.20, -.03))]
    HB = ((-.32, .82, -.28), (.32, 1.26, .38)); TB = ((-.36, .14, -.34), (.36, .92, .36))
    P = {"bark": (trunk, *TB, .0088, "body"), "belly": (belly, (-.17, .46, .1), (.17, .80, .30), .0065, "body"), "ring_b": (rings_b, (-.17, .46, .1), (.17, .80, .30), .0050, "body"), "head": (head, *HB, .0085, "head"), "mask": (mask, *HB, .0062, "head"), "top": (top, (-.2, 1.16, -.2), (.2, 1.25, .2), .0065, "head"), "ring": (rings, (-.2, 1.16, -.2), (.2, 1.25, .2), .0045, "head"),
         "ear": (ears, (-.54, .82, -.12), (.54, 1.24, .20), .0072, "head"), "vein": (earv, (-.54, .82, -.12), (.54, 1.24, .20), .0060, "head"), "nose": (nose, (-.05, .955, .28), (.05, 1.04, .36), .0042, "head"), "smile": (grin(head0, .958, .030, .0050, .2, .012), (-.07, .90, .2), (.07, .97, .38), .0034, "head"),
         "curl": (curls, (-.33, .72, -.33), (.33, .94, .33), .0052, "body"), "arm": (arms, (-.45, .42, -.06), (.42, .82, .30), .0080, "arm_"), "paw": (paws, (-.48, .39, .15), (.42, .91, .36), .0072, "arm_"), "leg": (legs, (-.40, -.01, -.24), (.40, .34, .30), .0085, "leg_"),
         "apron": (ap, (-.38, .16, -.2), (.38, .50, .38), .0070, "body"), "pocket": (pocket, (-.2, .23, .15), (.2, .40, .40), .0060, "body"), "rope": (belt, (-.34, .44, -.36), (.34, .54, .34), .0060, "body"), "rule": (rule, (.04, .29, .30), (.15, .50, .36), .0045, "body"), "chisel": (chis, (-.14, .34, .30), (-.06, .49, .38), .0045, "body"),
         "saw": (saw, (-.02, .40, -.98), (.02, 1.08, -.24), .0055, "tail_1"), "grip": (grip, (-.04, .32, -.45), (.04, .64, -.17), .0060, "tail_1"), "stud": (studs, (-.04, .40, -.45), (.04, .62, -.24), .0045, "tail_1"), "pencil": (pen, (.19, 1.09, -.16), (.31, 1.26, .26), .0048, "head"), "rubber": (rub, (.24, 1.19, -.22), (.32, 1.28, -.10), .0045, "head"), "point": (tip, (.18, 1.08, .21), (.26, 1.17, .32), .0040, "head"), "lead": (lead, (.19, 1.09, .26), (.24, 1.14, .33), .0030, "head"),
         "twig": (sprig, (-.02, 1.17, -.07), (.08, 1.39, .03), .0045, "sprig"), "leaf": (leaves, (-.20, 1.25, -.10), (.26, 1.60, .14), .0055, "sprig"), "leaf_v": (lv, (-.20, 1.25, -.10), (.26, 1.60, .14), .0048, "sprig"), "berry": (berry, (-.04, 1.22, -.0), (.12, 1.33, .08), .0045, "sprig"),
         "mallet": (mal, (-.56, .98, .18), (-.22, 1.22, .42), .0065, "arm_r"), "hoop": (hoops, (-.56, .97, .18), (-.22, 1.23, .42), .0055, "arm_r"), "haft": (haft, (-.43, .68, .22), (-.34, 1.24, .34), .0050, "arm_r")}
    look = dict(eye=(.108, 1.072, .043, .055), iris=((150, 78, 24), (255, 206, 98)), ink=(58, 34, 28), cheek=(.165, .985, (246, 150, 110)), brow=((96, 60, 40), 1.152, -.006, .016), mouth=(.93, "none"), depth=(.02, .40))
    make("penghewn", B, P, (head0, (-.200, .200), (.950, 1.172), look, "head", .0095))

# ---- Cucalma: the Cuca, who sleeps one night in seven years. So she took the night shift with the children ---
def cucalma():
    skull = lambda p: smin(ell(p, (0, 1.09, -.01), (.205, .165, .190)), ell(sx(p), (.100, 1.205, .075), (.082, .080, .078)), .04)
    upper = lambda p: smin(ell(p, (0, 1.065, .270), (.118, .058, .235)), ell(sx(p), (.050, 1.105, .455), (.040, .030, .040)), .03)
    lower = lambda p: smin(ell(p, (0, 1.000, .235), (.108, .045, .215)), cap(p, (0, .90, .0), (0, 1.02, .02), .115, .13), .05)
    top = lambda p: smin(skull(p), upper(p), .05)
    lipy = lambda p: 1.028 - .055 * np.sin(np.clip((p[..., 2] - .05) / .42, 0, 1) * np.pi) * .5 + .062 * ss(.24, .04, p[..., 2])
    skin = lambda p: smax(smin(top(p), smin(lower(p), cap(p, (0, .80, -.01), (0, 1.0, .0), .13, .13), .03), .012), -(np.abs(p[..., 1] - lipy(p)) - .0045 + 9 * (p[..., 2] < .06)), .004)
    chin = lambda p: np.maximum(np.abs(skin(p)) - .006, np.maximum(p[..., 1] - lipy(p) + .010, np.maximum(np.abs(p[..., 0]) - .10, -.02 - p[..., 2])))
    TT = [(z, s) for z in (.17, .27, .37) for s in (-1, 1)]; wide = lambda z: .118 * np.sqrt(max(0, 1 - ((z - .27) / .235) ** 2))
    teeth = lambda p: np.minimum.reduce([cap(p, (s * wide(z) * .95, 1.030, z), (s * wide(z) * 1.0, .990, z + .004), .015, .003) for z, s in TT])
    nost = lambda p: ell(sx(p), (.050, 1.124, .478), (.013, .012, .014)); scut = lambda p: np.minimum.reduce([ell(sx(p), (.030, 1.125 - .012 * i, .235 + .07 * i), (.018, .014, .022)) for i in range(3)])
    robe0 = lambda p: turned(p, [.075, .14, .35, .62, .80, .895], [.375, .372, .330, .262, .205, .135], 1.12)
    fold = lambda p: .010 * np.sin(ang(p) * 11) * ss(.55, .15, p[..., 1])
    robe = lambda p: robe0(p) - fold(p)
    PR = [(a + .32 * (i % 2), y) for i, y in enumerate((.19, .31, .43, .66, .77)) for a in np.arange(-3, 3.1, .64)]
    def prints(p):                                 # stars on the cloth
        u, y, d = ang(p), p[..., 1], FAR(p); r = r2(p)
        for a, c in PR: d = np.minimum(d, star(((u - a + np.pi) % (2 * np.pi) - np.pi) * r, y - c, .034))
        return np.maximum(np.maximum(np.abs(robe(p)) - .008, d), .045 - np.abs(p[..., 0]) - 9 * (p[..., 2] < 0))
    placket = lambda p: np.maximum(np.abs(robe0(p) - .014) - .010, np.maximum(np.abs(p[..., 0]) - .030, .1 - p[..., 2])); buttons = lambda p: np.minimum.reduce([ell(p, (0, y, z), (.021, .021, .014)) for y, z in ((.72, .222), (.36, .318), (.24, .340))])
    hem = lambda p: np.hypot(robe0(p) + .010 * 0, p[..., 1] - .090) - .040 - .012 * np.sin(ang(p) * 23) * np.sin(ang(p) * 7 + 1)
    collar = lambda p: smin(np.hypot(r2(p, 1.05) - .165, p[..., 1] - .865) - .045 - .010 * np.sin(ang(p) * 15), 9., .01)
    sash = lambda p: np.minimum(np.hypot(robe0(p) - .004, (p[..., 1] - .565) * .55) - .024, np.minimum.reduce([ell(tilt(p, (s * .070, .565, .290), 0, s * .35), (0, 0, 0), (.066, .036, .022)) for s in (-1, 1)] + [cap(p, (s * .02, .55, .29), (s * .065, .40, .335), .013, .022) for s in (-1, 1)] + [L(p - V(0, .565, .295)) - .030]))
    HL, HR = V(.405, .735, .265), V(-.300, .765, .335)
    AL, AR = [(.165, .81, .0), (.335, .66, .06), (.395, .725, .21)], [(-.165, .81, .0), (-.345, .635, .08), (-.310, .735, .27)]
    sleeves = lambda p: np.minimum(chain(p, AL, [.080, .092, .094], .03), chain(p, AR, [.080, .092, .094], .03)) - .006 * np.sin(p[..., 1] * 50 + p[..., 2] * 40) * 0
    cuffs = lambda p: np.minimum(ell(p, (.396, .722, .215), (.105, .080, .062)), ell(p, (-.306, .738, .275), (.105, .080, .062))) - .008 * np.sin(p[..., 0] * 90) * np.sin(p[..., 1] * 80)
    hands = lambda p: np.minimum.reduce([smin(L(p - h) - .056, dots([(tuple(h + V(sg * .052 + 0, .034 - .034 * i, .030)), .026) for i in range(3) for sg in ((1 if h[0] < 0 else -1),)])(p), .016) for h in (HL, HR)])
    slip = lambda p: smax(ell(sx(p), (.135, .055, .335), (.090, .062, .120)) - .007 * np.sin(p[..., 0] * 80) * np.sin(p[..., 1] * 90 + p[..., 2] * 60), .003 - p[..., 1], .008); pom = lambda p: L(sx(p) - V(.135, .110, .405)) - .036 - .006 * np.sin(p[..., 0] * 160) * np.sin(p[..., 1] * 150)
    # curls and rollers
    CB = [((x, 1.23 + .05 * np.cos(x * 9), -.13), .125) for x in (-.13, .0, .13)] + [((s * .215, 1.13, -.09), .115) for s in (-1, 1)] + [((s * .245, .99, -.10), .105) for s in (-1, 1)] + [((s * .225, .86, -.13), .092) for s in (-1, 1)] + [((s * .10, y, -.20), .125) for s in (-1, 1) for y in (1.10, .96, .82)] + [((0, .72, -.23), .10)]
    hair = lambda p: (lambda d: d - .010 * np.sin(p[..., 0] * 42 + p[..., 1] * 25) * np.sin(p[..., 1] * 38 - p[..., 2] * 30))(dots(CB)(p))
    RO = [((x, y, z), t) for x, y, z, t in ((-.150, 1.310, .010, .28), (.0, 1.350, .015, 0.), (.150, 1.310, .010, -.28), (-.080, 1.400, -.110, .12), (.085, 1.400, -.110, -.12), (-.285, 1.190, .0, .9), (.285, 1.190, .0, -.9), (.0, 1.29, -.25, 0.), (-.16, 1.20, -.26, .2), (.16, 1.20, -.26, -.2))]
    def rolls(p, part):
        d = FAR(p)
        for c, t in RO:
            q = tilt(p, c, 0, t); r = np.hypot(q[..., 1], q[..., 2]); x = np.abs(q[..., 0])
            if part == "hair": e = smax(r - .064 + .005 * np.cos(q[..., 0] * 150), x - .052, .018)
            else: e = np.maximum(np.maximum(r - .050, .036 - r), x - .078); e = np.minimum(e, np.maximum(np.abs(r - .050) - .010, np.abs(x - .070) - .009))
            d = np.minimum(d, e)
        return d
    TL = [(0, .20, -.27), (-.06, .13, -.50), (-.24, .095, -.68), (-.46, .090, -.70), (-.62, .14, -.58)]; TR = [.150, .118, .088, .058, .016]; TS = smooth(TL, 5); tw = np.interp(np.linspace(0, 1, len(TS)), np.linspace(0, 1, 5), TR)
    tail = lambda p: smax(rope(p, TL, TR, .02), .003 - p[..., 1], .01); spikes = lambda p: np.minimum.reduce([cap(p, (c[0], c[1] + w * .7, c[2]), (c[0], c[1] + w + .055, c[2]), .030 * (w / .12) ** .5, .004) for c, w in list(zip(TS, tw))[3:-2:2]])
    # the night-light on a stick: a moon with a mobile of stars
    S0, S1 = (.475, .01, .300), (.445, 1.42, .300); staff = lambda p: cap(p, S0, S1, .019, .016); MC = V(.445, 1.600, .300)
    moon = lambda p: smax(smax(np.hypot(p[..., 0] - MC[0], p[..., 1] - MC[1]) - .185, -(np.hypot(p[..., 0] - MC[0] - .075, p[..., 1] - MC[1] - .045) - .145), .010), np.abs(p[..., 2] - MC[2]) - .036, .020)
    HG = [(.435, 1.490, .16), (.545, 1.485, .235), (.60, 1.545, .15)]; ST = [V(x, y - l, .300) for x, y, l in HG]
    wire = lambda p: np.minimum.reduce([cap(p, (x, y, .30), (x, y - l, .30), .0045) for x, y, l in HG[1:]] + [np.hypot(np.hypot(p[..., 0] - .445, p[..., 1] - 1.415) - .024, p[..., 2] - .30) - .010])
    stars = lambda p: np.minimum.reduce([smax(star(p[..., 0] - c[0], p[..., 1] - c[1], .056), np.abs(p[..., 2] - c[2]) - .014, .008) for c in ST[1:]])
    # and the coffee
    M = V(-.300, .800, .425); mr = lambda p: np.hypot(p[..., 0] - M[0], p[..., 2] - M[2]); my = lambda p: p[..., 1] - M[1]
    mug = lambda p: np.minimum(smax(smax(mr(p) - .088, np.abs(my(p)) - .092, .012), -np.maximum(mr(p) - .073, -.07 - my(p)), .005), np.maximum(np.hypot(np.hypot(p[..., 0] - M[0] + .100, my(p)) - .046, p[..., 2] - M[2]) - .014, .080 - mr(p)))
    brew = lambda p: np.maximum(mr(p) - .075, np.abs(my(p) - .062) - .008); mark = lambda p: np.maximum(np.abs(mr(p) - .088) - .005, star(p[..., 0] - M[0], my(p), .046) + np.where(p[..., 2] < M[2], 9., 0))
    steam = lambda p: np.minimum(rope(p, [(M[0] - .02, .885, M[2]), (M[0] - .055, .955, M[2]), (M[0] - .005, 1.03, M[2]), (M[0] - .045, 1.12, M[2])], [.012, .021, .016, .004], .01), rope(p, [(M[0] + .035, .885, M[2]), (M[0] + .010, .94, M[2]), (M[0] + .050, 1.0, M[2]), (M[0] + .025, 1.06, M[2])], [.010, .016, .013, .003], .01))
    B = BASE(.30, .90, (.165, .81, 0), (.135, .12, .28)) + [("tail_1", 0, (0, .20, -.25)), ("moon", 3, tuple(map(float, S1))), ("steam", 4, (M[0], .87, M[2])), ("rolls", 2, (0, 1.25, -.05))]
    HD = ((-.24, .78, -.24), (.24, 1.32, .54)); HR_ = ((-.40, .60, -.38), (.40, 1.50, .11)); MB = ((.25, 1.28, .24), (.68, 1.80, .36)); MG = ((-.47, .68, .32), (-.19, .91, .53))
    P = {"skin": (skin, *HD, .0080, "head"), "chin": (chin, *HD, .0062, "head"), "tooth": (teeth, (-.15, .97, .13), (.15, 1.06, .41), .0042, "head"), "nostril": (nost, (-.08, 1.09, .44), (.08, 1.15, .51), .0040, "head"), "scute": (scut, (-.06, 1.07, .19), (.06, 1.16, .43), .0045, "head"), "hair": (hair, *HR_, .0092, "head"), "hair_b": (lambda p: rolls(p, "hair"), (-.40, 1.05, -.35), (.40, 1.50, .11), .0062, "rolls"), "roller": (lambda p: rolls(p, "core"), (-.40, 1.05, -.35), (.40, 1.50, .11), .0055, "rolls"),
         "robe": (robe, (-.42, .05, -.40), (.42, .92, .40), .0085, "body"), "print": (prints, (-.42, .12, -.40), (.42, .84, .40), .0060, "body"), "placket": (placket, (-.05, .08, .1), (.05, .84, .38), .0060, "body"), "button": (buttons, (-.03, .2, .2), (.03, .75, .37), .0045, "body"), "hem": (hem, (-.45, .02, -.41), (.45, .16, .41), .0082, "body"), "collar": (collar, (-.24, .79, -.23), (.24, .94, .23), .0068, "body"), "sash": (sash, (-.33, .37, -.30), (.33, .64, .38), .0065, "body"),
         "sleeve": (sleeves, (-.46, .52, -.12), (.52, .91, .38), .0085, "arm_"), "cuff": (cuffs, (-.44, .63, .13), (.52, .84, .36), .0070, "arm_"), "hand": (hands, (-.38, .67, .19), (.48, .85, .42), .0062, "arm_"), "slipper": (slip, (-.24, -.005, .2), (.24, .13, .47), .0070, "leg_"), "pom": (pom, (-.19, .06, .35), (.19, .16, .46), .0055, "leg_"), "tail": (tail, (-.68, -.005, -.84), (.17, .38, -.12), .0085, "tail_1"), "spike": (spikes, (-.62, .10, -.78), (.08, .42, -.24), .0060, "tail_1"),
         "staff": (staff, (.41, -.02, .27), (.48, 1.45, .34), .0062, "arm_l"), "moon": (moon, *MB, .0068, "moon"), "wire": (wire, *MB, .0040, "moon"), "star": (stars, (.44, 1.15, .27), (.68, 1.50, .33), .0048, "moon"), "mug": (mug, *MG, .0058, "arm_r"), "brew": (brew, *MG, .0055, "arm_r"), "mark": (mark, *MG, .0042, "arm_r"), "steam": (steam, (-.40, .86, .39), (-.22, 1.14, .46), .0050, "steam")}
    look = dict(eye=(.098, 1.218, .046, .050), iris=((198, 98, 20), (255, 226, 96)), pupil="slit", ink=(38, 40, 48), lid=((112, 170, 84, 255), .38), tilt=-.008, lash=3, bag=(150, 110, 170), mouth=(1., "none"), depth=(.0, .20))
    make("cucalma", B, P, (skull, (-.172, .172), (1.135, 1.280), look, "head", .005))

# ---- Curumico: the Curupira, whose feet point backwards. It became a trail guide, and every tour ends up lost ---
def curumico():
    head0 = lambda p: smin(ell(p, (0, .955, .02), (.200, .180, .175)), ell(p, (0, .895, .125), (.105, .080, .095)), .05)
    torso = lambda p: smin(ell(p, (0, .50, .0), (.165, .185, .140)), cap(p, (0, .60, .0), (0, .84, .0), .105, .10), .06)
    fur = lambda p: smin(head0(p) + .004, torso(p), .03)
    ears = lambda p: np.maximum(L((sx(p) - V(.215, .985, .015)) * V(1, .85, 1.8)) - .066, -L((sx(p) - V(.222, .985, .062)) * V(1, .85, 1.)) + .042)
    mask = paint(head0, lambda p: np.maximum(np.minimum(np.hypot((np.abs(p[..., 0]) - .082) / .108, (p[..., 1] - .968) / .110), np.hypot(p[..., 0] / .118, (p[..., 1] - .888) / .085)) * .1 - .1, .02 - p[..., 2]), .008)
    nose = lambda p: ell(p, (0, .918, .213), (.028, .018, .018)); jaw = lambda p: np.maximum(np.hypot(p[..., 0], (p[..., 1] - .882) * 1.25) - .070, p[..., 1] - .882 - 2.2 * p[..., 0] ** 2) + np.where(p[..., 2] < .1, 9., 0); gape = lambda p: np.maximum(np.abs(head0(p)) - .013, jaw(p)); fang = lambda p: np.maximum(np.abs(head0(p)) - .017, np.maximum(jaw(p) + .005, .858 + .012 * np.abs(((p[..., 0] / .030) % 1) - .5) * 2 - p[..., 1] - .004))
    # a mane of fire
    rng = np.random.default_rng(4); FL = []
    for row, (h, out, up, w, n) in enumerate(((.10, .17, .15, .052, 15), (-.02, .22, .20, .058, 13), (-.12, .20, .26, .056, 9))):
        for i in range(n):
            a = -1.32 * np.pi / 2 + np.pi / 2 + (i + .5 * (row % 2)) / (n - 1) * 1.32 * np.pi; c, s = np.cos(a), np.sin(a); j = rng.uniform(.85, 1.2); z = .055 - .085 * row
            o = V(c * .175, .945 + s * .155, z); m = V(c * (.215 + .3 * out), .950 + s * (.20 + .25 * out) + .02, z - .03); e = V(c * (.215 + out * .8 * j), .965 + s * (.20 + out * .75 * j) + up * .55 * j * max(s, 0) + .05, z - .10 - .03 * row)
            FL.append((tuple(o), tuple(m), tuple(e), w))
    for x, y in ((-.10, 1.02), (.0, 1.06), (.10, 1.02), (-.13, .92), (.0, .93), (.13, .92), (-.07, .83), (.07, .83)): FL.append(((x, y, -.10), (x * 1.5, y + .02, -.24), (x * 2.2, y + .15, -.37), .062))
    mane = locks(FL); quiff = locks([((x, 1.09, .10), (x * 1.6, 1.21, .15), (x * 2.6 + .03, 1.31 - abs(x), .12), .040) for x in (-.07, 0., .07)])
    # ranger clothes
    shirt0 = lambda p: turned(p, [.40, .52, .66, .77, .81], [.186, .182, .160, .128, .10], 1.12)
    shirt = lambda p: smin(shirt0(p), chain(sx(p), [(.13, .725, .0), (.232, .635, .03)], [.066, .078]), .03)
    strap = lambda p: np.maximum(np.abs(shirt0(p) - .014) - .010, np.maximum(np.abs(np.abs(p[..., 0]) - .098) - .020, .42 - p[..., 1])); patchs = lambda p: np.maximum(np.abs(shirt0(p) - .008) - .010, np.maximum(np.abs(np.hypot(p[..., 0] - .02, p[..., 1] - .60) - .0) - .034, .05 - p[..., 2]) + 9 * (np.abs(p[..., 0] - .02) > .06))
    scarf = lambda p: np.minimum(np.hypot(r2(p, 1.1) - .118, p[..., 1] - .800 + .05 * p[..., 2]) - .034, np.minimum(smax(np.maximum(np.abs(shirt0(p) - .022) - .012, np.abs(p[..., 0]) - .150 * np.clip((p[..., 1] - .625) / .15, 0, 1)), np.where(p[..., 2] < 0, 9., p[..., 1] - .79), .008), L(p - V(0, .765, .138)) - .032))
    shorts0 = lambda p: smin(turned(p, [.31, .36, .44], [.170, .188, .184], 1.1), cap(sx(p), (.092, .36, .0), (.108, .265, .0), .090, .098), .03); shorts = lambda p: smax(shorts0(p), .235 - p[..., 1], .01)
    belt = lambda p: np.maximum(np.abs(shorts0(p) - .010) - .011, np.abs(p[..., 1] - .425) - .017); buckle = lambda p: block(p, (0, .425, .180), (.030, .026, .012), .008)
    AL, AR = [(.23, .635, .03), (.295, .54, .10), (.255, .53, .235)], [(-.23, .635, .03), (-.375, .60, .06), (-.505, .665, .10)]
    arms = lambda p: np.minimum(chain(p, AL, [.046, .042, .038], .02), chain(p, AR, [.046, .042, .038], .02))
    HL, HR = V(.240, .530, .270), V(-.545, .690, .115)
    hands = lambda p: np.minimum(smin(L(p - HL) - .046, dots([(tuple(HL + V(-.03, .025 - .025 * i, .025)), .020) for i in range(3)])(p), .012), np.minimum.reduce([smin(L(p - HR) - .046, cap(p, tuple(HR), tuple(HR + V(-.120, .055, .015)), .020, .015), .012), cap(p, tuple(HR + V(-.01, .02, .03)), tuple(HR + V(.0, .075, .04)), .017, .013), dots([(tuple(HR + V(-.030, -.024 - .016 * i, .030)), .021) for i in range(2)])(p)]))
    # boots: heel to the front, toes to the back
    legs = lambda p: cap(sx(p), (.108, .27, .0), (.115, .16, .0), .054, .052)
    boot = lambda p: smax(smin(cap(sx(p), (.115, .185, .0), (.118, .08, .0), .070, .074), ell(sx(p), (.128, .062, -.125), (.080, .066, .115)), .04), .028 - p[..., 1], .008)
    sole = lambda p: smax(np.maximum(np.minimum(np.hypot((sx(p)[..., 0] - .128) / .088, (p[..., 2] + .125) / .124) - 1, np.hypot(sx(p)[..., 0] - .118, p[..., 2]) / .084 - 1) * .08, np.abs(p[..., 1] - .017) - .017), -9. + 0 * p[..., 1], .006) + .004 * (np.abs(((p[..., 2] / .036) % 1) - .5) < .2) * (p[..., 1] < .014)
    sock = lambda p: np.hypot(np.hypot(sx(p)[..., 0] - .115, p[..., 2]) - .060, p[..., 1] - .205) - .023
    lace = lambda p: np.maximum(np.abs(boot(p)) - .008, np.minimum.reduce([np.abs(p[..., 1] - y - .25 * (sx(p)[..., 0] - .12) * s) - .0065 for y in (.155, .120) for s in (-1, 1)] + [FAR(p)]) + np.where((p[..., 2] > -.03) | (np.abs(sx(p)[..., 0] - .12) > .045), 9., 0))
    TL = [(0, .42, -.13), (.06, .24, -.26), (.24, .16, -.36), (.43, .30, -.36), (.45, .52, -.30)]; tail = lambda p: rope(p, TL, [.040, .040, .038, .036, .034], .01); tuft = locks([((.45, .50, -.30), (.45 + x * .7, .62, -.30 + z), (.45 + x * 1.2 + .02, .80 - abs(x), -.28 + z), .042) for x, z in ((-.09, .0), (0, .03), (.09, .0), (.0, -.05))])
    # the pack, and its signpost
    pack = lambda p: block(p, (0, .575, -.225), (.150, .155, .080), .050); flap = lambda p: smax(block(p, (0, .665, -.228), (.160, .085, .092), .045), .015 * np.cos(p[..., 0] * 20) + .605 - p[..., 1], .01); roll = lambda p: smax(np.hypot(p[..., 1] - .800, p[..., 2] + .215) - .066, np.abs(p[..., 0]) - .205, .015); spiral = lambda p: np.maximum(np.abs(np.abs(p[..., 0]) - .204) - .005, np.abs((((np.hypot(p[..., 1] - .800, p[..., 2] + .215) / .024 + np.arctan2(p[..., 1] - .8, p[..., 2] + .215) / (2 * np.pi)) % 1) - .5)) * .024 - .0045 + 9 * (np.hypot(p[..., 1] - .8, p[..., 2] + .215) > .058))
    belts = lambda p: np.minimum(np.maximum(np.abs(np.hypot(p[..., 1] - .800, p[..., 2] + .215) - .070) - .008, np.abs(np.abs(p[..., 0]) - .115) - .016), np.maximum(np.abs(flap(p) - .004) - .008, np.maximum(np.abs(np.abs(p[..., 0]) - .085) - .015, p[..., 2] + .235)))
    X, Z = .16, -.335; post = lambda p: np.minimum(cap(p, (X - .03, .50, Z), (X + .035, 1.72, Z), .023, .021), L(p - V(X + .036, 1.735, Z)) - .034)
    def board(c, l, t, ry, m):
        """An arrow-shaped plank: length, tilt, turn and direction."""
        def f(p, part=0):
            q = p - V(*c); x, z = turn(q[..., 0], q[..., 2], ry); x, y = turn(x, q[..., 1], t); x = x * m
            if part: x = x + .02; return np.maximum(np.minimum.reduce([np.hypot((x - .0) / .7, y + .010) - .026] + [np.hypot(x - a, y - b) - .0095 for a, b in ((-.022, .024), (-.008, .032), (.008, .031), (.021, .022))]), np.abs(np.abs(z) - .017) - .005)
            return smax(np.maximum(np.maximum(np.abs(y) - .066, -x - l), x + np.abs(y) * .85 - l - .02), np.abs(z) - .016, .008)
        return f
    BD = [board((X + .03, 1.585, Z + .035), .215, .10, .15, 1), board((X + .02, 1.425, Z + .035), .200, -.12, -.2, -1), board((X + .01, 1.270, Z + .035), .175, .22, .1, 1)]
    # a map, held upside down
    MC = V(.120, .560, .345)
    def sheet_(p, t=.006): q = tilt(p, MC, .45, .10); x, y = q[..., 0], q[..., 1]; return np.maximum(np.maximum(np.abs(q[..., 2] - .028 * (np.abs(((x / .13) % 1) - .5) * 2 - .5)) * .85 - t, np.abs(x) - .175), np.abs(y) - .115)
    def marks(p, k):
        q = tilt(p, MC, .45, .10); x, y = -q[..., 0], -q[..., 1]; d = sheet_(p, .010)
        if k == 0: return np.maximum(d, np.minimum(np.abs(np.abs(x - .095) - np.abs(y - .045)) * .7 - .008 + 9 * (np.abs(x - .095) > .034), FAR(p)))
        if k == 1: return np.maximum(d, np.abs(y + .02 - .045 * np.sin(x * 26)) * .75 - .0055 + 9 * ((((x / .038) % 1) > .62) | (x > .085) | (x < -.150)))
        return np.maximum(d, np.minimum(np.hypot(x + .115, y - .055) - .030, np.hypot(x + .075, y - .065) - .024))
    B = BASE(.32, .84, (.15, .72, .0), (.108, .27, .0)) + bone_of(("tail_1", 1, (0, .42, -.12)), ("sign", 1, (X, .75, Z)), ("map", 3, tuple(HL)))
    MB = ((-.10, .40, .24), (.34, .73, .46)); HB = ((-.29, .77, -.18), (.29, 1.16, .25)); SG = ((-.18, 1.12, -.42), (.50, 1.80, -.22))
    P = {"fur": (fur, (-.22, .30, -.18), (.22, 1.16, .24), .0085, rise(.78, .88)), "earin": (ears, *HB, .0055, "head"), "mask": (mask, *HB, .0060, "head"), "nose": (nose, (-.04, .89, .18), (.04, .95, .24), .0035, "head"), "smile": (gape, (-.08, .81, .10), (.08, .91, .26), .0040, "head"), "fang": (fang, (-.08, .81, .10), (.08, .91, .26), .0038, "head"),
         "blaze": (mane, (-.62, .62, -.42), (.62, 1.66, .16), .0092, "head"), "blaze_b": (quiff, (-.30, 1.02, .02), (.32, 1.40, .24), .0070, "head"), "blaze_c": (tuft, (.24, .42, -.44), (.66, .88, -.18), .0070, "tail_1"), "tail": (tail, (-.08, .08, -.44), (.52, .50, -.08), .0070, "tail_1"),
         "shirt": (shirt, (-.33, .38, -.18), (.33, .84, .19), .0078, "body"), "strap": (strap, (-.14, .41, -.2), (.14, .82, .22), .0060, "body"), "badge": (patchs, (-.03, .55, .1), (.07, .65, .22), .0045, "body"), "scarf": (scarf, (-.18, .60, -.17), (.18, .86, .20), .0060, "body"), "shorts": (shorts, (-.23, .22, -.20), (.23, .46, .20), .0075, "body"), "belt": (belt, (-.23, .39, -.21), (.23, .46, .21), .0055, "body"), "buckle": (buckle, (-.04, .39, .16), (.04, .46, .20), .0040, "body"),
         "arm": (arms, (-.57, .47, -.04), (.36, .70, .29), .0068, "arm_"), "hand": (hands, (-.70, .47, .05), (.31, .80, .33), .0055, "arm_"), "leg": (legs, (-.18, .14, -.07), (.18, .34, .07), .0070, "leg_"), "boot": (boot, (-.22, .02, -.26), (.22, .27, .09), .0070, "leg_"), "sole": (sole, (-.23, -.005, -.27), (.23, .045, .10), .0058, "leg_"), "sock": (sock, (-.21, .17, -.09), (.21, .24, .09), .0055, "leg_"), "lace": (lace, (-.20, .09, -.13), (.20, .19, -.02), .0042, "leg_"),
         "pack": (pack, (-.17, .40, -.32), (.17, .75, -.13), .0075, "body"), "flap": (flap, (-.18, .58, -.34), (.18, .77, -.12), .0068, "body"), "roll": (roll, (-.23, .72, -.30), (.23, .88, -.13), .0068, "body"), "spiral": (spiral, (-.22, .72, -.30), (.22, .88, -.13), .0045, "body"), "belts": (belts, (-.15, .57, -.35), (.15, .89, -.12), .0055, "body"),
         "post": (post, (.08, .46, -.38), (.26, 1.79, -.28), .0062, "sign"), "board_a": (BD[0], *SG, .0060, "sign"), "board_b": (BD[1], *SG, .0060, "sign"), "board_c": (BD[2], *SG, .0060, "sign"), "print": (lambda p: np.minimum.reduce([b(p, 1) for b in BD]), *SG, .0050, "sign"),
         "map": (sheet_, *MB, .0055, "map"), "cross": (lambda p: marks(p, 0), *MB, .0042, "map"), "route": (lambda p: marks(p, 1), *MB, .0042, "map"), "wood": (lambda p: marks(p, 2), *MB, .0048, "map")}
    look = dict(eye=(.082, .975, .046, .054), iris=((20, 130, 70), (190, 250, 110)), ink=(40, 18, 34), brow=((255, 150, 40), 1.052, .010, .015), mouth=(1., "none"), depth=(.03, .30))
    make("curumico", B, P, (head0, (-.170, .170), (.880, 1.085), look, "head", .0105))

# ---- Dorotaro: the Dorotabo, who rose from the mud to ask for his rice field back. He got it, and talks of nothing else ---
def dorotaro():
    drip = lambda p, y0, a=.05: a * np.clip(np.sin(ang(p) * 9 + 1.) * .6 + np.sin(ang(p) * 5 + 2.2) * .5, -1, 1) + y0 - p[..., 1]
    head0 = lambda p: smin(ell(p, (0, .855, .02), (.285, .235, .255)), ell(p, (0, .76, .06), (.265, .130, .235)), .06)
    trunk = lambda p: smin(ell(p, (0, .44, .0), (.320, .290, .280)), cap(p, (0, .5, .0), (0, .74, .0), .24, .21), .08)
    AL, AR = [(.24, .60, .0), (.42, .50, .06), (.44, .40, .17)], [(-.24, .60, .0), (-.44, .62, .07), (-.42, .765, .12)]
    arms = lambda p: np.minimum(chain(p, AL, [.090, .080, .078], .04), chain(p, AR, [.090, .080, .072], .04))
    HL, HR = V(.445, .360, .200), V(-.420, .810, .125)
    fing = lambda p: np.minimum.reduce([cap(p, tuple(HL), tuple(HL + V(x * 1.35, -.105, .045)), .036, .030) for x in (-.050, .0, .050)] + [L(p - HL) - .078, L(p - HR) - .075] + [cap(p, tuple(HR + V(x, .02, .05)), tuple(HR + V(x, .095, .035)), .031, .027) for x in (-.055, .0, .055)])
    DR = [((.30, .47, .10), .08), ((.355, .455, -.02), .06), ((-.31, .53, .10), .09), ((-.37, .57, .02), .06), ((.17, .70, .235), .07), ((-.10, .665, .27), .05), ((-.21, .70, .19), .09)]
    drops = lambda p: np.minimum.reduce([smin(cap(p, c, (c[0], c[1] - l, c[2]), .022, .012), L(p - V(c[0], c[1] - l - .010, c[2])) - .021, .015) for c, l in DR])
    legs = lambda p: smin(cap(sx(p), (.155, .24, .0), (.165, .08, .02), .105, .100), smax(ell(sx(p), (.170, .060, .070), (.115, .062, .150)), .024 - p[..., 1], .01), .04)
    def mud(p): d = smin(head0(p), trunk(p), .05); d = smin(d, smin(arms(p), fing(p), .03), .035); d = smin(d, legs(p), .06); return smin(d, drops(p), .025) - .004 * np.sin(p[..., 1] * 26 + 2 * np.sin(p[..., 0] * 9))
    wet = lambda p: np.maximum(np.abs(mud(p)) - .006, np.maximum(np.hypot(p[..., 0] / .20, (p[..., 1] - .43) / .19) * .19 - .19 + .012 * np.sin(np.arctan2(p[..., 0], p[..., 1] - .43) * 7), .05 - p[..., 2]))
    mouth = lambda p: np.maximum(np.abs(mud(p)) - .010, np.maximum(np.abs(np.hypot(p[..., 0], (p[..., 1] - .785) * 1.35) - .105) - .0062, p[..., 1] - .735) + 9 * (p[..., 2] < .1)); tooth = lambda p: np.maximum(np.abs(mud(p)) - .013, block(p, (.030, .697, .25), (.020, .018, .10), .006)); gap = lambda p: np.maximum(np.abs(mud(p)) - .010, np.maximum(np.hypot(p[..., 0], (p[..., 1] - .785) * 1.35) - .105, p[..., 1] - .735) + 9 * (p[..., 2] < .1))
    # a hat of straw that the rice grew through
    hq = lambda p: tilt(p, (0, 1.045, -.055), -.20, .06); hr = lambda q: np.hypot(q[..., 0], q[..., 2])
    def hat(p): q = hq(p); r = hr(q); d = q[..., 1] - .250 * (1 - (r / .47) ** 1.15); return smax(smax(np.abs(d) * .85 - .014 - .005 * np.abs(np.sin(r * 62)), r - .465 - .006 * np.sin(ang(q) * 40), .008), -(r - .050), .008)
    def ribs(p): q = hq(p); r = hr(q); d = q[..., 1] - .250 * (1 - (r / .47) ** 1.15); a = np.abs(((ang(q) / (2 * np.pi) * 12) % 1) - .5) * 2 * np.pi / 12 * r; return np.maximum(np.minimum(np.abs(d - .014) - .010 + np.maximum(np.abs(a) - .008, 0), np.hypot(r - .462, d) - .019), np.maximum(.052 - r, r - .482))
    band = lambda p: np.minimum(rope(sx(p), [(.285, 1.05, .02), (.292, .88, .07), (.200, .665, .175), (.0, .628, .262)], [.013] * 4, .005), smin(L(p - V(0, .625, .275)) - .026, cap(sx(p), (.0, .62, .28), (.045, .55, .30), .012, .016), .01))
    tip = V(0, 1.045, -.055) + V(-.012, .235, -.045); STK = []
    for i, (a, r, h) in enumerate(((.3, .20, .34), (1.5, .24, .30), (2.6, .18, .36), (3.7, .23, .31), (4.7, .22, .35), (5.6, .24, .28), (0., .04, .42))):
        o = V(np.sin(a), 0, np.cos(a)); STK.append([tuple(map(float, q)) for q in (tip - V(0, .06, 0) + o * .012, tip + o * r * .22 + V(0, h * .62, 0), tip + o * r * .75 + V(0, h, 0), tip + o * r * 1.45 + V(0, h * .80, 0))])
    stalk = lambda p: np.minimum.reduce([rope(p, q, [.010, .009, .007, .004], .003, 4) for q in STK]); GR = []
    for q in STK:
        s = smooth(q, 8)[13:]
        for j, c in enumerate(s): GR.append((tuple(map(float, V(*c) + V(.013 * np.sin(j * 2.4), -.010, .013 * np.cos(j * 2.4)))), .0165))
    grain = dots(GR); blade = lambda p: np.minimum.reduce([leaf(p, [tuple(map(float, tip - V(0, .04, 0))), tuple(map(float, tip + V(np.sin(a) * .07, .16, np.cos(a) * .07))), tuple(map(float, tip + V(np.sin(a) * .25, .20 + .03 * np.sin(a * 5), np.cos(a) * .25)))], .020, (np.cos(a), 0, -np.sin(a)), .005) for a in (.9, 2.1, 3.2, 4.3, 5.2, 6.2)])
    # the straw cape on his back
    ST = np.sin
    def straw(p, y0, y1, r0, r1):
        a = ang(p); y = p[..., 1]; r = r0 + (r1 - r0) * np.clip((y1 - y) / (y1 - y0), 0, 1); f = .010 * np.abs(np.sin(a * 34 + 2 * np.sin(y * 9))); e = y0 + .035 * np.abs(((a * 17 / np.pi) % 1) - .5) * 2 + .012 * np.sin(a * 13)
        return smax(np.maximum(np.abs(r2(p, 1.06) - r - f) * .85 - .017, np.maximum(e - y, y - y1)), (1.15 - np.abs(a)) * .25, .01)
    cape = lambda p: np.minimum.reduce([straw(p, .235, .46, .325, .420), straw(p, .385, .62, .290, .385), straw(p, .535, .735, .235, .350)]); cord = lambda p: np.minimum(np.maximum(np.hypot(r2(p, 1.06) - .262, p[..., 1] - .712) - .021 + .005 * np.sin(ang(p) * 40 + p[..., 1] * 60), (.95 - np.abs(ang(p))) * .25), FAR(p))
    # a pole with two baskets: seedlings on one side, his lunch on the other
    PY = lambda x: .955 - .16 * x * x; PZ = -.02; pole = lambda p: np.minimum(rope(p, [(x, .765 - .20 * x * x, -.15) for x in (-.80, -.4, .0, .4, .80)], [.022, .026, .028, .026, .022], .005), FAR(p))
    KC = [V(-.750, .19, -.15), V(.750, .19, -.15)]
    def basket(p):
        d = FAR(p)
        for c in KC:
            q = p - c; r = hr(q); w = .118 + .16 * (q[..., 1] + .09); a = ang(q); d = np.minimum(d, smax(smax(r - w - .007 * np.sign(np.sin(a * 11)) * np.sin(q[..., 1] * 95), np.abs(q[..., 1]) - .095, .01), -np.maximum(r - w + .020, -.07 - q[..., 1]), .006)); d = np.minimum(d, np.hypot(r - .148, q[..., 1] - .093) - .016)
        return d
    ropes = lambda p: np.minimum.reduce([cap(p, tuple(c + V(.146 * np.sin(a), .095, .146 * np.cos(a))), (c[0], .650, -.15), .0065) for c in KC for a in (.5, 2.6, 4.7)] + [L(p - V(c[0], .650, -.15)) - .024 for c in KC])
    soil = lambda p: (lambda q: np.maximum(hr(q) - .125, np.abs(q[..., 1] - .055) - .018 - .006 * np.sin(q[..., 0] * 60) * np.sin(q[..., 2] * 50)))(p - KC[0]); SH = [(r * np.sin(a), r * np.cos(a), a) for r, a in [(0., 0.)] + [(.065, i * 1.05) for i in range(6)] + [(.10, .5 + i * 1.05) for i in range(6)]]
    shoots = lambda p: np.minimum.reduce([leaf(p, [tuple(map(float, KC[0] + V(x, .06, z))), tuple(map(float, KC[0] + V(x * 1.25, .15, z * 1.25))), tuple(map(float, KC[0] + V(x * 1.9 + .01, .21 + .02 * np.sin(a * 7), z * 1.9)))], .013, (np.cos(a), 0, -np.sin(a)), .005) for x, z, a in SH])
    RB = [((-.055, .115, .045), .1), ((.060, .115, .035), -.15), ((.0, .115, -.060), .0), ((.004, .205, .010), .06)]
    def riceball(p, nori=False):
        d = FAR(p)
        for c, t in RB:
            q = tilt(p, KC[1] + V(*c), 0, t); x, y, z = np.abs(q[..., 0]), q[..., 1], q[..., 2]; tri = np.maximum(-y - .035, x * .866 + y * .5 - .035)
            e = smax(tri, np.abs(z) - .030, .030) - .010
            d = np.minimum(d, np.maximum(np.abs(e) - .005, np.maximum(x - .024, y - .012)) if nori else e)
        return d
    # a frog on the brim
    FC = V(.255, 1.150, .165); frog = lambda p: (lambda q: smin(smin(ell(q, (0, .035, 0), (.052, .038, .055)), ell(sx(q), (.025, .078, .022), (.020, .020, .020)), .012), ell(sx(q), (.052, .016, .0), (.026, .015, .040)), .010))(tilt(p, FC, .22, -.35)); feye = lambda p: (lambda q: ell(sx(q), (.027, .082, .038), (.0115, .0125, .008)))(tilt(p, FC, .22, -.35)); fbel = lambda p: np.maximum(np.abs(frog(p)) - .004, (lambda q: np.maximum(np.hypot(q[..., 0] / .036, (q[..., 1] - .020) / .026) * .03 - .03, -q[..., 2]))(tilt(p, FC, .22, -.35)))
    sand = lambda p: np.minimum(np.maximum(np.hypot((sx(p)[..., 0] - .170) / .130, (p[..., 2] - .055) / .185) * .13 - .13, np.abs(p[..., 1] - .014) - .014 - .004 * np.sin(p[..., 2] * 90)), np.minimum(rope(sx(p), [(.075, .02, .09), (.130, .115, .100), (.170, .130, .150)], [.013] * 3, .004), rope(sx(p), [(.275, .02, .09), (.220, .115, .100), (.170, .130, .150)], [.013] * 3, .004)))
    B = BASE(.25, .72, (.24, .60, 0), (.155, .24, 0)) + bone_of(("pole", 1, (0, .765, -.15)), ("load_a", 7, (-.75, .65, -.15)), ("load_b", 7, (.75, .65, -.15)), ("rice", 2, tuple(tip)), ("frog", 2, tuple(FC)))
    core = lambda p: np.minimum(trunk(p), head0(p)); skin = limbs_skin(core, [("arm_", lambda v: np.minimum(arms(v), fing(v)), .06, lambda v: (np.abs(v[:, 0]) > .20) * 1.), ("leg_", legs, .08, lambda v: ss(.34, .20, v[:, 1]))], (.64, .78))
    side = lambda v: {"load_a": (v[:, 0] < 0) * 1., "load_b": (v[:, 0] > 0) * 1.}; HT = ((-.54, .82, -.60), (.54, 1.34, .46)); RC = ((-.42, 1.12, -.50), (.42, 1.76, .34))
    P = {"mud": (mud, (-.55, .01, -.32), (.56, 1.12, .34), .0105, skin), "wet": (wet, (-.24, .2, .0), (.24, .66, .34), .0072, "body"), "gap": (gap, (-.13, .66, .1), (.13, .75, .33), .0048, "head"), "smile": (mouth, (-.13, .66, .1), (.13, .75, .33), .0042, "head"), "tooth": (tooth, (.0, .67, .2), (.06, .73, .33), .0036, "head"),
         "hat": (hat, *HT, .0085, "head"), "rib": (ribs, *HT, .0068, "head"), "band": (band, (-.33, .52, -.03), (.33, 1.08, .33), .0055, "head"), "stalk": (stalk, *RC, .0056, "rice"), "grain": (grain, *RC, .0062, "rice"), "blade": (blade, *RC, .0056, "rice"),
         "cape": (cape, (-.47, .20, -.46), (.47, .76, .24), .0085, "body"), "cord": (cord, (-.30, .67, -.30), (.30, .75, .20), .0060, "body"), "pole": (pole, (-.84, .58, -.19), (.84, .81, -.11), .0068, "pole"), "basket": (basket, (-.92, .08, -.32), (.92, .31, .02), .0068, side), "ropes": (ropes, (-.91, .26, -.31), (.91, .69, .01), .0048, side), "soil": (soil, (-.89, .2, -.29), (-.61, .28, -.01), .0065, "load_a"), "shoot": (shoots, (-1.0, .22, -.40), (-.50, .45, .10), .0052, "load_a"),
         "riceball": (riceball, (.60, .24, -.29), (.90, .48, -.02), .0060, "load_b"), "nori": (lambda p: riceball(p, True), (.60, .24, -.29), (.90, .48, -.02), .0046, "load_b"), "frog": (frog, tuple(FC - .11), tuple(FC + .13), .0048, "frog"), "frog_b": (fbel, tuple(FC - .11), tuple(FC + .13), .0038, "frog"), "frog_e": (feye, tuple(FC - .11), tuple(FC + .13), .0030, "frog"), "sandal": (sand, (-.31, -.005, -.14), (.31, .15, .26), .0060, "leg_")}
    look = dict(eye=(.0, .885, .098, .108), iris=((150, 84, 26), (255, 214, 96)), ink=(44, 32, 40), cheek=(.185, .800, (226, 132, 112)), mouth=(1., "none"), depth=(.05, .40))
    make("dorotaro", B, P, (mud, (-.235, .235), (.755, 1.010), look, "head", .005))

# ---- Botolero: the Boto, a river dolphin who turns into a handsome stranger at parties. He came down to the sea to sing ---
def botolero():
    head0 = lambda p: smin(ell(p, (0, 1.14, -.01), (.195, .185, .200)), ell(p, (0, 1.205, .095), (.140, .115, .120)), .05)
    beak = lambda p: smin(cap(p, (0, 1.095, .14), (0, 1.085, .470), .070, .034), ell(p, (0, 1.095, .15), (.105, .075, .10)), .04)
    lipy = lambda p: 1.082 + .035 * ss(.24, .06, p[..., 2]) + .008 * np.sin(np.clip((p[..., 2] - .2) / .28, 0, 1) * np.pi)
    neck = lambda p: cap(p, (0, .82, -.02), (0, 1.05, -.02), .150, .165)
    skin = lambda p: smax(smin(smin(head0(p), beak(p), .035), neck(p), .05), -(np.abs(p[..., 1] - lipy(p)) - .0048 + 9 * ((p[..., 2] < .06) | (p[..., 1] > 1.2))), .004)
    pale = lambda p: np.maximum(np.abs(skin(p)) - .006, np.maximum(p[..., 1] - lipy(p) + .010, .0 - p[..., 2]) + 9 * (p[..., 1] < .95))
    torso = lambda p: turned(p, [.40, .50, .66, .80, .90, .94], [.222, .236, .230, .200, .150, .12], 1.12)
    open_ = lambda p: np.where(p[..., 2] > 0, .030 + .52 * np.clip(p[..., 1] - .60, 0, 1) - np.abs(p[..., 0]) + .55 * np.clip(.56 - p[..., 1], 0, 1), -9.)
    AL, AR = [(.185, .835, .0), (.345, .665, .10), (.290, .675, .330)], [(-.185, .835, .0), (-.375, .800, .06), (-.530, .905, .15)]
    sleeve = lambda p: np.minimum(chain(p, AL, [.078, .070, .066], .03), chain(p, AR, [.078, .070, .066], .03))
    jack0 = lambda p: smin(torso(p) - .034 - .06 * np.clip(.50 - p[..., 1], 0, .2), sleeve(p), .035)
    jacket = lambda p: smax(smax(jack0(p), -(torso(p) - .002), .005), open_(p), .008)
    trim = lambda p: np.maximum(np.abs(jack0(p) - .010) - .012, np.maximum(np.abs(open_(p) + .030 + .05 * ss(.60, .78, p[..., 1])) - .024 - .040 * ss(.60, .78, p[..., 1]), np.maximum(.45 - p[..., 1], p[..., 1] - .905)) + 9 * (p[..., 2] < 0))
    shirt = lambda p: np.maximum(torso(p) - .006, -p[..., 2] - .02); wing = lambda p: np.minimum(smax(np.maximum(np.abs(neck(p) - .022) - .011, np.abs(p[..., 1] - .915 - .16 * np.clip(-p[..., 2], -.2, .1)) - .026), .035 + .9 * np.clip(.945 - p[..., 1], 0, 1) - np.abs(p[..., 0]) - 9 * (p[..., 2] < 0), .008), FAR(p))
    chainlet = lambda p: np.minimum.reduce([L(p - V(x, .765 + 2.6 * x * x, .187 - .9 * x * x)) - .0095 for x in np.linspace(-.085, .085, 9)] + [star(p[..., 0], p[..., 1] - .738, .032) + 9 * (np.abs(p[..., 2] - .200) > .012)])
    sash = lambda p: np.maximum(np.abs(torso(p) - .006) - .016 - .004 * np.sin(p[..., 1] * 150), np.abs(p[..., 1] - .465) - .042); ends = lambda p: np.minimum(tape(p, [(-.13, .47, .225), (-.17, .37, .255), (-.15, .27, .25)], [.022, .028, .034], (1, 0, .3)), tape(p, [(-.14, .47, .225), (-.215, .39, .235), (-.235, .31, .235)], [.020, .026, .032], (1, 0, .3))) - .009
    legs = lambda p: smax(smin(turned(p, [.34, .40, .48], [.200, .225, .220], 1.12), cap(sx(p), (.105, .38, .0), (.118, .12, .01), .110, .092), .03), .085 - p[..., 1], .012)
    shoe = lambda p: smax(smin(ell(sx(p), (.128, .055, .035), (.076, .060, .105)), ell(sx(p), (.134, .042, .135), (.066, .044, .085)), .03), .012 - p[..., 1], .006); cap_ = lambda p: np.maximum(np.abs(shoe(p)) - .006, np.minimum(.135 - p[..., 2], np.maximum(p[..., 2] + .010, .03 - p[..., 1]))); sole = lambda p: np.maximum(np.abs(p[..., 1] - .008) - .010, shoe(p + V(0, .028, 0)) - .004)
    FL_, FR_ = V(.262, .680, .440), V(-.590, .945, .190)
    hands = lambda p: np.minimum(smin(L(p - FL_) - .058, dots([(tuple(FL_ + V(-.045, .030 - .030 * i, .030)), .024) for i in range(3)])(p), .014), smin(L(p - FR_) - .054, np.minimum.reduce([cap(p, tuple(FR_), tuple(FR_ + V(*o)), .030, .017) for o in ((-.105, .055, .02), (-.095, .105, .02), (-.050, .120, .025), (-.085, .0, .05))]), .016))
    cuff = lambda p: np.minimum(rod(p, (.304, .672, .310), (.284, .677, .355), .070, .01), rod(p, (-.515, .898, .143), (-.552, .920, .165), .070, .01))
    TL = [(0, .42, -.18), (0, .24, -.36), (0, .13, -.54), (0, .16, -.70)]; tail0 = lambda p: rope(p, TL, [.120, .090, .062, .044], .02)
    def fluke(p): x = np.abs(p[..., 0]); z = -p[..., 2] - .70; y = p[..., 1] - .175 - .22 * x * x - .30 * np.clip(z, 0, 1); lead = z - .62 * x + .015; back = .150 + .62 * x - 1.4 * x * x - .11 * np.exp(-(x / .045) ** 2) - z; return smax(np.maximum(-np.minimum(lead + .06, 9.), -back) * .75, np.maximum(np.abs(y) * .9 - .026 + .05 * x, x - .27), .02)
    tail = lambda p: smin(tail0(p), fluke(p), .04)
    # his hat hides the blowhole, or tries to
    HO = V(.02, 1.545, -.045); hq = lambda p: tilt(p, HO, -.10, -.17); hr = lambda q: np.hypot(q[..., 0], q[..., 2] * .92)
    brim = lambda q: smax(np.abs(q[..., 1] - .55 * np.clip(np.abs(q[..., 0]) - .13, 0, 1) ** 1.4 + .20 * np.clip(q[..., 2] - .12, 0, 1)) - .012, hr(q) - .285, .010)
    hat = lambda p: (lambda q: smin(brim(q), smax(smax(hr(q) - .165 + .10 * q[..., 1], np.maximum(-q[..., 1], q[..., 1] - .155 + .055 * np.exp(-(q[..., 0] / .040) ** 2) + .12 * np.clip(-q[..., 2], 0, 1) * 0), .025), -(np.maximum(hr(q) - .140, q[..., 1] - .10)), .006), .015))(hq(p)); band = lambda p: (lambda q: np.maximum(np.abs(hr(q) - .165 + .10 * q[..., 1]) - .010, np.abs(q[..., 1] - .040) - .026))(hq(p))
    weave = lambda p: (lambda q: np.minimum(ell(q, (.165, .075, .06), (.018, .075, .030)), ell(tilt(q, (.165, .08, .02), .5), (0, 0, 0), (.012, .070, .022))))(hq(p))
    spout = lambda p: smin(rope(p, [(0, 1.30, -.05), (.005, 1.40, -.05), (.012, 1.50, -.05)], [.050, .038, .060], .01) - .006 * np.sin(ang(p) * 6 + p[..., 1] * 40), np.minimum.reduce([rope(p, [(.01, 1.485, -.05), (.01 + .12 * np.sin(a), 1.515, -.05 + .12 * np.cos(a)), (.01 + .215 * np.sin(a), 1.44, -.05 + .215 * np.cos(a)), (.01 + .25 * np.sin(a), 1.355, -.05 + .25 * np.cos(a))], [.034, .030, .022, .008], .006, 4) for a in np.arange(7) * 2 * np.pi / 7 + .25]), .02)
    drops = dots([((.01 + r * np.sin(a), y, -.05 + r * np.cos(a)), s) for a, r, y, s in ((.6, .30, 1.40, .017), (1.7, .31, 1.33, .020), (2.9, .29, 1.42, .015), (4.2, .32, 1.36, .019), (5.4, .30, 1.41, .016), (.2, .29, 1.31, .013), (5.0, .29, 1.28, .014))])
    # the microphone
    M0, M1 = (.400, .02, .330), (.215, .860, .545); pole = lambda p: np.minimum(np.minimum(cap(p, M0, M1, .016), cap(p, (.340, .30, .400), (.294, .505, .452), .023)), smax(ell(p, (M0[0], .010, M0[2]), (.135, .040, .135)), .0 - p[..., 1], .006))
    MQ = lambda p: tilt(p, (.180, .955, .580), .15, .20); mr = lambda q: np.maximum(np.abs(q[..., 0]) / .062, np.abs(q[..., 2]) / .056)
    capsule = lambda q: block(q, (0, 0, 0), (.066, .098, .056), .052); mic = lambda p: (lambda q: np.maximum(capsule(q), np.abs(((q[..., 1] / .034) % 1) - .5) * .034 - .0125))(MQ(p)); core = lambda p: capsule(MQ(p)) + .010; yoke = lambda p: (lambda q: np.minimum(np.maximum(np.abs(capsule(q)) - .010, np.minimum(np.abs(q[..., 0]) - .012, np.abs(q[..., 1] + .012) - .011)), cap(q, (0, -.10, 0), (.01, -.14, 0), .020)))(MQ(p))
    # a rose on the lapel
    RC = V(.150, .775, .188); rq = lambda p: tilt(p, RC, -.35, -.25)
    def rose(p): q = rq(p); r = np.hypot(q[..., 0], q[..., 1]); a = np.arctan2(q[..., 0], q[..., 1]); return smax(ell(q, (0, 0, 0), (.050, .050, .036)) - .006 * np.sin(a * 5 + r * 60), -(np.abs(((r / .017 + a / (2 * np.pi)) % 1) - .5) * .017 - .0022 + 9 * (q[..., 2] < .005)), .003)
    rleaf = lambda p: np.minimum(leaf(p, [tuple(map(float, RC + V(-.02, -.03, .0))), tuple(map(float, RC + V(-.06, -.05, .02))), tuple(map(float, RC + V(-.10, -.04, .01)))], .022, (0, 1, .3), .005), leaf(p, [tuple(map(float, RC + V(.02, -.03, .0))), tuple(map(float, RC + V(.05, -.07, .01))), tuple(map(float, RC + V(.06, -.11, .0)))], .022, (1, 0, .3), .005))
    B = BASE(.40, .95, (.185, .835, 0), (.108, .36, 0)) + bone_of(("tail_1", 1, (0, .42, -.18)), ("hat", 2, tuple(HO)), ("mic", 0, M0))
    MB = ((.06, .77, .46), (.31, 1.10, .70)); HT = ((-.30, 1.47, -.38), (.34, 1.76, .28))
    P = {"skin": (skin, (-.22, .82, -.23), (.22, 1.35, .53), .0082, rise(.90, 1.0)), "pale": (pale, (-.20, .94, -.02), (.20, 1.13, .53), .0050, "head"), "shirt": (shirt, (-.25, .42, -.04), (.25, .95, .24), .0080, "body"), "wing": (wing, (-.2, .84, -.2), (.2, 1.0, .2), .0055, "body"), "chain": (chainlet, (-.10, .69, .13), (.10, .80, .23), .0036, "body"), "jacket": (jacket, (-.62, .39, -.29), (.46, .97, .42), .0080, lambda v: (lambda o: {"arm_l": o * (v[:, 0] > 0), "arm_r": o * (v[:, 0] <= 0), "body": 1 - o})(ss(.20, .29, np.abs(v[:, 0])) * ss(.60, .68, v[:, 1]))), "trim": (trim, (-.30, .42, .0), (.30, .92, .30), .0060, "body"),
         "sash": (sash, (-.27, .41, -.25), (.27, .52, .25), .0062, "body"), "ends": (ends, (-.30, .25, .18), (-.08, .49, .29), .0055, "body"), "trouser": (legs, (-.25, .07, -.22), (.25, .48, .22), .0085, "leg_"), "shoe": (shoe, (-.22, -.005, -.08), (.22, .12, .23), .0060, "leg_"), "toecap": (cap_, (-.22, -.005, -.08), (.22, .12, .23), .0048, "leg_"), "sole": (sole, (-.23, -.01, -.09), (.23, .03, .24), .0055, "leg_"),
         "hand": (hands, (-.73, .60, .12), (.40, 1.10, .53), .0060, "arm_"), "cuff": (cuff, (-.64, .58, .06), (.42, 1.0, .42), .0060, "arm_"), "tail": (tail, (-.31, .03, -.98), (.31, .56, -.08), .0085, "tail_1"), "spout": (spout, (-.29, 1.28, -.36), (.31, 1.58, .26), .0068, "head"), "drop": (drops, (-.36, 1.25, -.42), (.38, 1.46, .30), .0055, "head"),
         "hat": (hat, *HT, .0072, "hat"), "band": (band, *HT, .0058, "hat"), "plume": (weave, *HT, .0050, "hat"), "pole": (pole, (.18, -.005, .18), (.55, .90, .60), .0060, "mic"), "mic": (mic, *MB, .0050, "mic"), "core": (core, *MB, .0068, "mic"), "yoke": (yoke, *MB, .0048, "mic"), "rose": (rose, tuple(RC - .07), tuple(RC + .07), .0036, "body"), "rose_l": (rleaf, tuple(RC - .13), tuple(RC + .13), .0042, "body")}
    look = dict(eye=(.112, 1.180, .034, .040), iris=((60, 70, 170), (150, 220, 255)), ink=(74, 30, 60), lid=((246, 150, 178, 255), .30), tilt=-.008, lash=2, cheek=(.142, 1.108, (238, 92, 130)), brow=((176, 70, 112), 1.248, -.010, .012), mouth=(1., "none"), depth=(-.02, .24))
    make("botolero", B, P, (head0, (-.176, .176), (1.085, 1.275), look, "head", .0045))

# ---- Amabrella: the Amabie, who foretells harvests and plagues. Now she does the weather, is always right, and nobody listens ---
def amabrella():
    head0 = lambda p: smin(ell(p, (0, 1.015, .02), (.205, .190, .185)), ell(sx(p), (.09, .950, .07), (.11, .085, .11)), .05)
    body0 = lambda p: turned(p, [.16, .24, .40, .60, .76, .88], [.10, .165, .190, .150, .110, .085], 1.08)
    skin = lambda p: smin(head0(p), cap(p, (0, .70, .0), (0, .92, .0), .085, .085), .03)
    def scaled(p):
        u = ang(p) * .19; y = p[..., 1]; r = np.floor(y / .042); c = ((u / .060 + .5 * (r % 2)) % 1 - .5) * .060; f = y - r * .042; return -.008 * ss(.030, .0, np.hypot(c, f - .034) - .006) - .004
    fins = [(0., .30), (2.15, .29), (-2.15, .29)]
    def fin(p):                                    # she stands on three fins
        d = FAR(p)
        for a, l in fins:
            x, z = turn(p[..., 0], p[..., 2], a); x, z = p[..., 0] * np.cos(a) - p[..., 2] * np.sin(a), p[..., 0] * np.sin(a) + p[..., 2] * np.cos(a); y = p[..., 1]
            k = np.clip((z - .03) / l, 0, 1); h = .20 * (1 - k) ** 1.5 + .020; w = .045 + .165 * k ** 1.2; end = z - l + .055 * np.abs(np.cos(x * 23)) - .03 - .0 * k
            d = smin(d, smax(np.maximum(np.maximum(np.abs(x) - w, end), .02 - z), np.abs(y - h) - .030 + .014 * k - .004 * np.cos(x * 70), .018), .03)
        return smax(d, .003 - p[..., 1], .008)
    tail = lambda p: smin(body0(p) + scaled(p) * ss(.22, .28, p[..., 1]), fin(p), .05)
    fintip = lambda p: np.maximum(np.abs(tail(p)) - .006, np.maximum(p[..., 1] - .075, .215 - r2(p) + .012 * np.sin(ang(p) * 17)))
    beak = lambda p: (lambda q: smax(np.maximum(np.abs(q[..., 0]) * .8 + np.abs(q[..., 1]) * 1.05, 0) * .8 - .052 * np.clip((.315 - p[..., 2]) / .12, 0, 1.25), -(np.abs(q[..., 1] + .004) - .0035 + 9 * (p[..., 2] < .19)), .006))(p - V(0, .945, 0)) + np.where(p[..., 2] < .10, 9., 0)
    ear = lambda p: np.minimum.reduce([leaf(sx(p), [(.185, .99, .02), (.27, .99 + dy * .5, .0), (.355, .99 + dy, -.02)], .034, (0, 1, .2), .008) for dy in (.11, .02, -.07)] + [leaf(sx(p), [(.185, .99, .02), (.26, 1.0, .0), (.30, 1.01, -.01)], .075, (0, 1, .2), .004)])
    # hair down to the ground, in two colours
    cap_h = lambda p: smax(ell(p, (0, 1.045, -.025), (.232, .205, .215)), np.where(p[..., 2] > -.02, 1.095 + .10 * np.abs(p[..., 0]) * 0 - .9 * np.clip(np.abs(p[..., 0]) - .10, 0, 1) + .35 * (p[..., 2] < .06) * 0 - p[..., 1], -9.), .02)
    HS = []
    for i, a in enumerate(np.linspace(1.30, 2 * np.pi - 1.30, 13)):
        o = V(np.sin(a), 0, np.cos(a)); w = V(np.cos(a), 0, -np.sin(a)); k = .015 * np.sin(i * 2.3); s = 1 if i < 6 else -1; b = .045 + .02 * (i % 3)
        HS.append(([tuple(map(float, q)) for q in (V(0, 1.12, -.03) + o * .13, V(0, .96, -.02) + o * .215, V(0, .70, -.02) + o * (.225 + k) + w * .03, V(0, .42, -.02) + o * (.275 + k) - w * .03, V(0, .17, -.02) + o * (.335 + k) + w * .02, V(0, b, -.02) + o * .430 + w * .03, V(0, b + .07, -.02) + o * .485 + w * .05)], i % 2))
    hairs = lambda p, c: np.minimum.reduce([rope(p, q, [.05, .072, .074, .076, .070, .045, .010], .015, 4) for q, k in HS if k == c])
    FR = [([(m * .02, 1.215, .075), (m * .10, 1.170, .165), (m * .175, 1.065, .150), (m * .205, .93, .115), (m * .225, .76, .13), (m * .20, .64, .165), (m * .235, .575, .19)], [.030, .050, .046, .040, .036, .026, .006]) for m in (-1, 1)]
    bangs = [([(0, 1.225, .055), (-.045, 1.165, .175), (-.075, 1.105, .195)], [.040, .042, .005]), ([(.02, 1.225, .055), (.040, 1.170, .175), (.045, 1.115, .205)], [.040, .036, .005])]
    front_a = lambda p: np.minimum(cap_h(p), rope(p, *bangs[0], .02)) - .003 * np.sin(p[..., 0] * 90); front_b = lambda p: np.minimum.reduce([rope(p, *f, .02) for f in FR] + [rope(p, *bangs[1], .02)]) - .003 * np.sin(p[..., 0] * 90 + p[..., 1] * 30)
    # a yellow rain cape
    ch = lambda p: turned(p, [.50, .60, .72, .83, .87], [.285, .262, .205, .130, .10], 1.10) - .008 * np.sin(ang(p) * 7) * ss(.80, .55, p[..., 1])
    cape = lambda p: smax(ch(p), np.where(p[..., 2] > 0, .012 + .10 * np.clip(.80 - p[..., 1], 0, 1) - np.abs(p[..., 0]), -9.), .006); capeh = lambda p: np.maximum(np.abs(ch(p) + .004) - .014, np.minimum(np.abs(p[..., 1] - .520) - .012, np.abs(.024 + .10 * np.clip(.80 - p[..., 1], 0, 1) - np.abs(p[..., 0])) - .011 + 9 * (p[..., 2] < 0))); toggle = lambda p: np.minimum(rod(p, (-.045, .775, .165), (.045, .775, .165), .014), rod(p, (-.050, .700, .205), (.050, .700, .205), .014)); collar = lambda p: np.hypot(r2(p, 1.05) - .105, p[..., 1] - .865) - .030
    AL, AR = [(.15, .73, .02), (.275, .625, .09), (.285, .64, .225)], [(-.15, .73, .02), (-.275, .610, .08), (-.255, .660, .215)]
    arms = lambda p: np.minimum(chain(p, AL, [.046, .040, .034], .02), chain(p, AR, [.046, .040, .034], .02)); HL, HR = V(.285, .650, .262), V(-.250, .675, .250)
    hands = lambda p: np.minimum.reduce([smin(L(p - h) - .042, dots([(tuple(h + V(-.02 if h[0] > 0 else .022, .026 - .026 * i, .026)), .019) for i in range(3)])(p), .012) for h in (HL, HR)])
    # the umbrella, striped like a beach
    U0, U1 = V(-.255, .55, .262), V(-.150, 1.76, .06); ux = (U1 - U0) / np.linalg.norm(U1 - U0); C0 = U1; e1 = np.cross(ux, V(0, 0, 1)); e1 = e1 / np.linalg.norm(e1); e2 = np.cross(e1, ux)
    def canopy(p, k):
        q = p - C0; h, x, z = q @ ux, q @ e1, q @ e2; r = np.hypot(x, z); a = np.arctan2(x, z); s = np.abs(((a / (2 * np.pi) * 8) % 1) - .5) * 2
        dome = h + .20 * (r / .60) ** 1.9 - .018 * np.cos(a * 8) * (r / .6) ** 2 * -1; d = smax(np.abs(dome) * .82 - .009, r - .585 - .038 * s, .006)
        if k == 2: return np.maximum(np.minimum(np.hypot(dome * .82 + .012, (1 - s) * np.pi / 8 * r) - .008, 9.), r - .625)
        m = np.floor(a / (2 * np.pi) * 8 + .0) % 2; edge = np.minimum(((a / (2 * np.pi) * 8) % 1), 1 - ((a / (2 * np.pi) * 8) % 1)) * 2 * np.pi / 8 * r; return np.maximum(d, np.where(m == k, -edge, edge))
    shaft = lambda p: np.minimum(cap(p, tuple(U0), tuple(U1 + ux * .06), .0125), rope(p, [tuple(map(float, U0 + V(0, 0, 0))), tuple(map(float, U0 + V(-.005, -.06, .01))), tuple(map(float, U0 + V(-.045, -.085, .012))), tuple(map(float, U0 + V(-.075, -.045, .01)))], [.019] * 4, .004))
    SC = V(*(U1 + ux * .155)); sun = lambda p: (lambda q: np.minimum(ell(q, (0, 0, 0), (.055, .055, .026)), np.maximum(star(q[..., 0], q[..., 1], .105, 9, .50), np.abs(q[..., 2]) - .010)))(p - SC)
    # her own small cloud
    CC = V(.375, 1.330, .110); CL = [((0, 0, 0), .080), ((.085, -.012, .0), .062), ((-.085, -.012, .01), .060), ((.040, .048, -.01), .060), ((-.038, .042, .0), .055), ((.02, -.01, .045), .062)]; cloud = lambda p: (lambda q: smax(np.minimum.reduce([L(q - V(*c)) - r for c, r in CL]), -.045 - q[..., 1], .02))(p - CC)
    bolt = lambda p: (lambda q: smax(np.minimum.reduce([L(np.stack([q[..., 0] - np.clip(((q[..., 0] - a[0]) * (b[0] - a[0]) + (q[..., 1] - a[1]) * (b[1] - a[1])) / ((b[0] - a[0]) ** 2 + (b[1] - a[1]) ** 2), 0, 1) * (b[0] - a[0]) - a[0], q[..., 1] - np.clip(((q[..., 0] - a[0]) * (b[0] - a[0]) + (q[..., 1] - a[1]) * (b[1] - a[1])) / ((b[0] - a[0]) ** 2 + (b[1] - a[1]) ** 2), 0, 1) * (b[1] - a[1]) - a[1]], -1)) - w for a, b, w in (((.03, -.04), (-.012, -.105), .017), ((-.012, -.105), (.030, -.110), .012), ((.030, -.110), (-.005, -.185), .010))]), np.abs(q[..., 2] - .02) - .012, .004))(p - CC)
    rain = lambda p: np.minimum.reduce([smin(L(p - CC - V(x, y, z)) - .014, cap(p, tuple(CC + V(x, y, z)), tuple(CC + V(x, y + .034, z)), .010, .002), .006) for x, y, z in ((-.09, -.10, .02), (.095, -.09, .0), (-.055, -.17, -.02), (.075, -.17, .03), (-.10, -.235, .0), (.10, -.25, -.01), (.0, -.25, .04))])
    # the forecast: a paddle with today's weather
    PC = V(.400, .840, .285); pq = lambda p: tilt(p, PC, .05, -.10); sign = lambda p: np.minimum((lambda q: smax(np.hypot(q[..., 0], q[..., 1]) - .130, np.abs(q[..., 2]) - .013, .010))(pq(p)), rod(p, (.262, .53, .262), (.365, .74, .280), .014)); rim = lambda p: (lambda q: np.hypot(np.hypot(q[..., 0], q[..., 1]) - .130, q[..., 2]) - .013)(pq(p))
    s_sun = lambda p: (lambda q: np.maximum(np.minimum(np.hypot(q[..., 0], q[..., 1]) - .040, np.maximum(np.maximum(np.abs(np.hypot(q[..., 0], q[..., 1]) - .072) - .017, np.abs(((np.arctan2(q[..., 0], q[..., 1]) / (2 * np.pi) * 8) % 1) - .5) * 2 * np.pi / 8 * .072 - .0085), 0 * q[..., 0] - 9)), np.abs(np.abs(q[..., 2]) - .014) - .005))(pq(p))
    B = BASE(.22, .88, (.15, .73, .02), (.05, .05, 0)) + bone_of(("tress", 2, (0, .95, -.15)), ("cloud", 1, tuple(CC)), ("umbrella", 4, tuple(HR)), ("sign", 3, tuple(HL)))
    hb = lambda v: (lambda t: {"tress": t, "head": 1 - t})(ss(1.0, .70, v[:, 1])); UM = ((-.85, 1.42, -.64), (.55, 1.84, .76)); HA = ((-.58, .005, -.62), (.58, 1.22, .32)); CB = ((.19, 1.03, .0), (.57, 1.47, .27)); SB = ((.24, .68, .22), (.56, 1.0, .34))
    P = {"skin": (skin, (-.24, .68, -.19), (.24, 1.23, .24), .0082, rise(.84, .92)), "beak": (beak, (-.10, .87, .10), (.10, 1.02, .33), .0050, "head"), "ear": (ear, (-.40, .86, -.06), (.40, 1.16, .07), .0062, "head"), "tail": (tail, (-.36, -.005, -.30), (.36, .74, .36), .0072, "body"), "fin": (fintip, (-.36, -.005, -.30), (.36, .10, .36), .0058, "body"),
         "hair_a": (lambda p: hairs(p, 0), *HA, .0100, hb), "hair_b": (lambda p: hairs(p, 1), *HA, .0100, hb), "hair_c": (front_a, (-.26, .84, -.26), (.26, 1.29, .25), .0070, "head"), "hair_d": (front_b, (-.29, .55, .02), (.29, 1.28, .26), .0066, hb), "cape": (cape, (-.31, .48, -.29), (.31, .88, .29), .0066, "body"), "capeh": (capeh, (-.31, .48, -.29), (.31, .88, .29), .0056, "body"), "toggle": (toggle, (-.07, .67, .14), (.07, .80, .23), .0042, "body"), "collar": (collar, (-.15, .82, -.15), (.15, .91, .15), .0060, "body"),
         "arm": (arms, (-.34, .56, -.03), (.34, .79, .28), .0062, "arm_"), "hand": (hands, (-.31, .60, .20), (.34, .73, .32), .0050, "arm_"), "canopy_a": (lambda p: canopy(p, 0), *UM, .0085, "umbrella"), "canopy_b": (lambda p: canopy(p, 1), *UM, .0085, "umbrella"), "rib": (lambda p: canopy(p, 2), *UM, .0072, "umbrella"), "shaft": (shaft, (-.36, .44, .0), (-.10, 1.86, .30), .0052, "umbrella"), "sun": (sun, tuple(SC - .12), tuple(SC + .12), .0050, "umbrella"),
         "cloud": (cloud, *CB, .0065, "cloud"), "bolt": (bolt, *CB, .0044, "cloud"), "rain": (rain, *CB, .0044, "cloud"), "sign": (sign, (.22, .50, .22), (.56, .99, .34), .0055, "sign"), "rim": (rim, *SB, .0050, "sign"), "sunny": (s_sun, *SB, .0044, "sign")}
    look = dict(eye=(.100, 1.030, .046, .058), iris=((190, 60, 130), (255, 190, 120)), ink=(40, 40, 84), lash=3, cheek=(.150, .955, (255, 150, 160)), mouth=(1., "none"), depth=(.0, .26))
    make("amabrella", B, P, (head0, (-.186, .186), (.915, 1.115), look, "head", .0045))

# ---- Mulanterna: the headless mule. She runs the lost property office, and has found everything there but her own head ---
def mulanterna():
    coat0 = lambda p: turned(p, [.34, .44, .60, .76, .92, 1.03, 1.08], [.325, .290, .240, .222, .225, .180, .13], 1.14) - .012 * np.sin(ang(p) * 8 + .4) * ss(.62, .36, p[..., 1])
    AL, AR = [(.205, .985, .0), (.365, .84, .02), (.420, .69, .08)], [(-.205, .985, .0), (-.390, .865, .06), (-.420, 1.02, .200)]
    sleeve = lambda p: np.minimum(chain(p, AL, [.088, .076, .072], .03), chain(p, AR, [.088, .076, .072], .03)); slit = lambda p: np.where(p[..., 2] > 0, .85 * np.clip(.56 - p[..., 1], 0, 1) - np.abs(p[..., 0] + .02), -9.)
    coat = lambda p: smax(smin(coat0(p), sleeve(p), .035), slit(p), .01); flap = lambda p: np.maximum(np.abs(coat0(p) - .004) - .009, np.maximum(np.abs(p[..., 0] + .085) - .006, .56 - p[..., 1]) + 9 * ((p[..., 2] < 0) | (p[..., 1] > .97)))
    BT = [(x, y) for y in (.62, .74, .86) for x in (-.050, .110)]; button = lambda p: np.maximum(np.abs(coat0(p) - .008) - .012, np.minimum.reduce([np.hypot(p[..., 0] - x, p[..., 1] - y) - .023 for x, y in BT]) + np.where(p[..., 2] < 0, 9., 0))
    belt = lambda p: np.maximum(np.abs(coat0(p) - .008) - .012, np.abs(p[..., 1] - .675) - .026 + 9 * (np.abs(ang(p)) < 1.9)); hem = lambda p: np.maximum(np.abs(coat(p) - .001) - .010, np.minimum(np.abs(p[..., 1] - .385) - .012, FAR(p))) + 9 * (np.abs(p[..., 0]) > .36)
    capelet = lambda p: smax(turned(p, [.82, .90, 1.0, 1.07, 1.10], [.305, .285, .225, .150, .12], 1.12) - .010 * np.sin(ang(p) * 9) * ss(1.0, .84, p[..., 1]), np.where(p[..., 2] > 0, .03 + .5 * np.clip(1.03 - p[..., 1], 0, 1) - np.abs(p[..., 0]), -9.), .008); piping = lambda p: np.maximum(np.abs(capelet(p)) - .010, np.minimum(p[..., 1] - .838, FAR(p)))
    collar = lambda p: smax(np.abs(np.hypot(p[..., 0], p[..., 2] * 1.05) - .135 - .30 * np.clip(p[..., 1] - 1.06, 0, 1)) - .013, np.maximum(np.maximum(1.045 - p[..., 1], p[..., 1] - 1.175 + .16 * np.clip(p[..., 2] + .05, 0, 1)), np.where(p[..., 2] > 0, .045 - np.abs(p[..., 0]), -9.)), .008)
    neck = lambda p: smax(cap(p, (0, .9, .0), (0, 1.13, .0), .115, .112), p[..., 1] - 1.115, .012)
    legs = lambda p: np.minimum(chain(sx(p), [(.118, .46, .0), (.125, .30, .045), (.128, .15, -.030), (.130, .10, .0)], [.110, .078, .050, .056], .03), 9.); feather = lambda p: np.hypot(np.hypot(sx(p)[..., 0] - .130, p[..., 2]) - .055, p[..., 1] - .125) - .026 - .010 * np.sin(np.arctan2(sx(p)[..., 0] - .13, p[..., 2]) * 9)
    hoof_ = lambda q: smax(np.hypot(q[..., 0], q[..., 2] * .92) - .074 - .30 * np.clip(.11 - q[..., 1], 0, .1), np.maximum(q[..., 1] - .108, .022 - q[..., 1]), .012); hoof = lambda p: hoof_(sx(p) - V(.132, 0, .020)); shoe = lambda p: (lambda q: np.maximum(np.abs(np.hypot(q[..., 0], q[..., 2] * .92) - .086) - .024, np.abs(q[..., 1] - .012) - .014))(sx(p) - V(.132, 0, .020))
    HL, HR = V(.425, .615, .100), V(-.424, 1.085, .235); hand = lambda p: np.minimum(smax(np.hypot(p[..., 0] - HL[0], p[..., 2] - HL[2]) - .062, np.abs(p[..., 1] - HL[1]) - .050, .02), smax(np.hypot(p[..., 0] - HR[0], p[..., 2] - HR[2]) - .062, np.abs(p[..., 1] - HR[1]) - .050, .02))
    cuff = lambda p: np.minimum(rod(p, (.408, .725, .068), (.420, .675, .085), .084, .012), rod(p, (-.413, .985, .180), (-.421, 1.035, .208), .084, .012)); arm_f = lambda p: np.minimum(cap(p, AL[2], tuple(HL), .054), cap(p, AR[2], tuple(HR), .054))
    # an old signal lantern where the head should be
    LC = V(0, 1.375, .02); lr = lambda p: np.hypot(p[..., 0], p[..., 2] - LC[2]); y_ = lambda p: p[..., 1] - LC[1]; fz = lambda p: np.hypot(p[..., 0], y_(p))
    drum = lambda p: smax(smin(smax(lr(p) - .165, np.abs(y_(p)) - .150, .02), smax(fz(p) - .165, np.abs(p[..., 2] - .11) - .110, .015), .015), -np.maximum(fz(p) - .132, .150 - p[..., 2]), .005)
    base = lambda p: np.minimum(smax(lr(p) - .130 - .25 * np.clip(-.15 - y_(p), 0, 1), np.abs(y_(p) + .175) - .034, .01), 9.); bezel = lambda p: np.hypot(fz(p) - .146, p[..., 2] - .225) - .024; rivet = lambda p: np.minimum.reduce([L(p - V(.146 * np.sin(a), LC[1] + .146 * np.cos(a), .247)) - .0095 for a in np.arange(8) * np.pi / 4 + np.pi / 8])
    lens = lambda p: smax(ell(p, (0, LC[1], .150), (.150, .150, .105)), np.maximum(fz(p) - .134, .165 - p[..., 2]), .005)
    hood = lambda p: smax(np.abs(fz(p) - .160) - .010, np.maximum(np.abs(p[..., 2] - .255) - .055 + .0 * p[..., 0], .055 - y_(p)), .006)
    roof = lambda p: np.minimum.reduce([smax(lr(p) - .185 + .85 * np.clip(y_(p) - .145, 0, 1), np.abs(y_(p) - .190) - .045, .010), smax(lr(p) - .078, np.abs(y_(p) - .265) - .040, .008), smax(lr(p) - .115 + .9 * np.clip(y_(p) - .30, 0, 1), np.abs(y_(p) - .325) - .025, .008)]); vents = lambda p: np.maximum(np.abs(lr(p) - .078) - .006, np.maximum(np.abs(y_(p) - .268) - .020, np.abs(((ang(p - V(0, 0, LC[2])) / (2 * np.pi) * 10) % 1) - .5) * 2 * np.pi / 10 * .078 - .012))
    ring_ = lambda p: np.minimum(np.hypot(np.hypot(p[..., 0], y_(p) - .400) - .062, p[..., 2] - LC[2]) - .013, L(p - V(0, LC[1] + .350, LC[2])) - .022)
    side = lambda s: lambda p: ell(p, (s * .178, LC[1] + .005, .015), (.030, .052, .052)); rims = lambda p: np.hypot(np.hypot(y_(p) - .005, p[..., 2] - .015) - .055, np.abs(p[..., 0]) - .176) - .015
    # ears and a mane of fire
    EA = [((m * .115, 1.545, .0), (m * .205, 1.70, .02), (m * .190, 1.905, .03), .070) for m in (-1, 1)] + [((m * .120, 1.55, -.03), (m * .27, 1.63, -.02), (m * .325, 1.74, -.02), .038) for m in (-1, 1)]
    MN = [((x, 1.50 - .115 * i, -.120 - .012 * i), (x * 2.2, 1.56 - .115 * i, -.27 - .01 * i), (x * 3.2 + .02 * (-1) ** i, 1.66 - .115 * i, -.395), .068) for i in range(5) for x in (-.05, .05)] + [((.0, 1.56, -.10), (.0, 1.68, -.19), (.02, 1.83, -.27), .058)]
    NK = [((.115 * np.sin(a), 1.10, .110 * np.cos(a)), (.155 * np.sin(a), 1.155, .150 * np.cos(a)), (.205 * np.sin(a), 1.225 + .02 * np.sin(a * 5), .195 * np.cos(a)), .036) for a in np.arange(11) * 2 * np.pi / 11 + .2]; ears = locks(EA); mane = locks(MN); fire = locks(NK)
    tail = lambda p: rope(p, [(0, .60, -.22), (0, .60, -.36), (.02, .48, -.45), (.05, .34, -.46)], [.034, .032, .036, .040], .01); tuft = locks([((.05, .36, -.46), (.05 + x, .24, -.48 + z), (.05 + x * 2.2, .10 + abs(x) * .6, -.52 + z * 2), .052) for x, z in ((-.05, .0), (.0, -.04), (.05, .0), (.0, .04))])
    # a suitcase somebody forgot, and the ticket for whatever you are looking for
    SC = V(.440, .370, .100); sq = lambda p: p - SC; case = lambda p: (lambda q: block(q, (0, 0, 0), (.085, .160, .225), .030))(sq(p)); seam = lambda p: (lambda q: np.maximum(np.abs(case(p)) - .008, np.minimum(np.abs(q[..., 0]) - .007, np.abs(np.abs(q[..., 2]) - .125) - .018)))(sq(p)); corner = lambda p: (lambda q: np.maximum(np.abs(case(p)) - .011, L(np.abs(q) - V(.085, .160, .225)) - .070))(sq(p)); grip = lambda p: (lambda q: np.minimum(np.hypot(np.maximum(np.abs(q[..., 2]) - .035, 0), np.hypot(q[..., 0], 0)) * 0 + rope(np.stack([q[..., 0], q[..., 1], np.abs(q[..., 2])], -1), [(0, .155, .075), (0, .205, .062), (0, .222, .0)], [.015, .016, .019], .005), FAR(p)))(sq(p))
    def stick(k):                                  # labels from everywhere
        S = [((.03, -.065), .042, 0), ((-.055, .045), .046, 1), ((.055, .070), .036, 2), ((-.06, -.085), .032, 2), ((.0, .0), .0, 0)]
        def f(p):
            q = sq(p); u, v, d = q[..., 2], q[..., 1], FAR(p)
            for (a, b), rr, c in S[:4]:
                if c == k: d = np.minimum(d, np.hypot(u - a, v - b) - rr if k != 1 else np.maximum(np.abs(u - a) - rr * 1.1, np.abs(v - b) - rr * .72))
            return np.maximum(np.abs(np.abs(q[..., 0]) - .086) - .006, d)
        return f
    q_mark = glyph("?", .110, DEJAVU, 4); TC = V(-.425, 1.250, .320); tq = lambda p: tilt(p, TC, .0, .16)
    def tag(p): q = tq(p); x, y = np.abs(q[..., 0]), q[..., 1]; return smax(smax(np.maximum(np.maximum(x - .080, np.abs(y) - .125), (x + y) * .75 - .125), np.abs(q[..., 2]) - .009, .006), .013 - np.hypot(x, y - .095), .003)
    ink = lambda p: (lambda q: np.maximum(q_mark(q[..., 0], q[..., 1] + .025), np.abs(np.abs(q[..., 2]) - .010) - .004))(tq(p)); eyelet = lambda p: (lambda q: np.hypot(np.hypot(q[..., 0], q[..., 1] - .095) - .018, q[..., 2]) - .007)(tq(p)); string = lambda p: rope(p, [(-.445, 1.342, .318), (-.470, 1.40, .29), (-.43, 1.38, .25), (-.424, 1.14, .240)], [.006] * 4, .002)
    B = BASE(.42, 1.10, (.205, .985, 0), (.118, .44, 0)) + bone_of(("tail_1", 1, (0, .60, -.22)), ("case", 3, (.44, .60, .10)), ("tag", 4, (-.424, 1.30, .26)), ("mane", 2, (0, 1.45, -.10)))
    LN = ((-.22, 1.16, -.19), (.22, 1.86, .33)); SB = (tuple(SC - V(.10, .18, .24)), tuple(SC + V(.10, .27, .24))); TG = ((-.54, 1.10, .28), (-.31, 1.40, .36)); armw = lambda v: (lambda o: {"arm_l": o * (v[:, 0] > 0), "arm_r": o * (v[:, 0] <= 0), "body": 1 - o})(ss(.21, .30, np.abs(v[:, 0])) * ss(.52, .58, v[:, 1]))
    P = {"coat": (coat, (-.51, .32, -.35), (.51, 1.10, .35), .0090, armw), "flap": (flap, (-.12, .54, .05), (-.05, .99, .30), .0055, "body"), "button": (button, (-.09, .58, .05), (.15, .90, .30), .0046, "body"), "belt": (belt, (-.28, .63, -.28), (.28, .72, .10), .0060, "body"), "hem": (hem, (-.37, .35, -.33), (.37, .42, .33), .0062, "body"), "capelet": (capelet, (-.34, .80, -.32), (.34, 1.12, .32), .0072, "body"), "piping": (piping, (-.34, .80, -.32), (.34, .86, .32), .0062, "body"), "collar": (collar, (-.2, 1.03, -.2), (.2, 1.2, .2), .0062, "body"),
         "neck": (neck, (-.13, 1.0, -.13), (.13, 1.13, .13), .0085, "body"), "leg": (legs, (-.25, .06, -.13), (.25, .52, .14), .0085, "leg_"), "feather": (feather, (-.24, .07, -.11), (.24, .18, .11), .0062, "leg_"), "hoof": (hoof, (-.25, .01, -.10), (.25, .12, .14), .0062, "leg_"), "shoe": (shoe, (-.26, -.01, -.12), (.26, .035, .15), .0055, "leg_"), "hand": (hand, (-.50, .55, .02), (.50, 1.15, .31), .0065, "arm_"), "wrist": (arm_f, (-.49, .55, .02), (.49, 1.15, .30), .0070, "arm_"), "cuff": (cuff, (-.52, .64, -.03), (.52, 1.07, .30), .0065, "arm_"),
         "drum": (drum, *LN, .0072, "head"), "base": (base, *LN, .0065, "head"), "bezel": (bezel, *LN, .0062, "head"), "rivet": (rivet, *LN, .0040, "head"), "lens": (lens, *LN, .0065, "head"), "hood": (hood, *LN, .0058, "head"), "roof": (roof, *LN, .0065, "head"), "vent": (vents, *LN, .0045, "head"), "ring": (ring_, *LN, .0052, "head"), "lamp_r": (side(-1), (-.22, 1.30, -.06), (-.13, 1.46, .09), .0052, "head"), "lamp_g": (side(1), (.13, 1.30, -.06), (.22, 1.46, .09), .0052, "head"), "rim": (rims, (-.20, 1.29, -.07), (.20, 1.47, .10), .0048, "head"),
         "blaze": (ears, (-.38, 1.44, -.14), (.38, 1.95, .14), .0072, "mane"), "blaze_b": (mane, (-.26, .96, -.46), (.26, 1.88, -.02), .0082, "mane"), "blaze_c": (fire, (-.25, 1.04, -.25), (.25, 1.28, .25), .0068, "body"), "tail": (tail, (-.08, .27, -.52), (.13, .66, -.17), .0070, "tail_1"), "blaze_d": (tuft, (-.14, .04, -.68), (.24, .43, -.36), .0070, "tail_1"),
         "case": (case, *SB, .0072, "case"), "seam": (seam, *SB, .0056, "case"), "corner": (corner, *SB, .0058, "case"), "grip": (grip, *SB, .0052, "case"), "label_a": (stick(0), *SB, .0050, "case"), "label_b": (stick(1), *SB, .0050, "case"), "label_c": (stick(2), *SB, .0050, "case"), "tag": (tag, *TG, .0050, "tag"), "ink": (ink, *TG, .0038, "tag"), "eyelet": (eyelet, *TG, .0036, "tag"), "string": (string, (-.50, 1.12, .21), (-.40, 1.43, .34), .0036, "tag")}
    look = dict(eye=(.056, 1.380, .034, .050), iris=((120, 44, 20), (236, 110, 30)), ink=(74, 28, 26), lash=2, cheek=(.090, 1.318, (255, 150, 90)), mouth=(1.312, "small"), depth=(.10, .32))
    make("mulanterna", B, P, (lens, (-.128, .128), (1.262, 1.470), look, "head", .004), .42)

# ---- Semafang: the Bifang, a one-legged crane that is blamed for every fire. So it became the signalman and carries the sand itself ---
def semafang():
    head0 = lambda p: ell(p, (0, 1.560, .100), (.130, .120, .145)); N = [(0, 1.08, .10), (0, 1.22, .185), (0, 1.36, .145), (0, 1.48, .080), (0, 1.56, .08)]
    neck = lambda p: rope(p, N, [.125, .080, .062, .066, .085], .04); torso = lambda p: smin(ell(p, (0, .95, -.02), (.225, .235, .275)), cap(p, (0, .93, -.18), (0, .88, -.40), .120, .040), .08)
    body = lambda p: smin(smin(torso(p), neck(p), .08), head0(p), .04)
    beak = lambda p: smax(smin(cap(p, (0, 1.545, .20), (0, 1.500, .600), .050, .007), ell(p, (0, 1.55, .19), (.062, .050, .06)), .02), -(np.abs(p[..., 1] - 1.540 + (p[..., 2] - .2) * .115) - .0038), .003)
    crest = lambda p: np.minimum.reduce([leaf(p, [(x * .3, 1.655, .06), (x, 1.76 + .02 * (1 - abs(x) * 8), -.02), (x * 2.0, 1.84 - abs(x) * .5, -.15)], .032, (1, 0, .3), .010) for x in (-.07, .0, .07)]); cap_ = lambda p: np.maximum(np.abs(head0(p)) - .008, np.maximum(1.630 - p[..., 1] + .25 * np.abs(p[..., 0]) , -.05 - p[..., 2]))
    def marks(p):                                  # red flames in its feathers, as in the old books
        a, y = np.arctan2(p[..., 0], p[..., 2] + .02), p[..., 1]; back = np.abs(a) > 1.2; k = np.abs(((a / .52) % 1) - .5) * 2; return np.maximum(np.abs(torso(p)) - .006, np.where(back, np.maximum(np.abs(y - .80 - .11 * k ** 1.4) - .024 * (1 - .3 * k), y - 1.05), 9.))
    ringn = lambda p: np.maximum(np.abs(neck(p)) - .006, np.minimum(np.abs(p[..., 1] - 1.415) - .013, np.abs(p[..., 1] - 1.455) - .008) + 9 * (p[..., 2] < -.05))
    # a high-visibility waistcoat
    vest0 = lambda p: smin(torso(p), rope(p, N[:2], [.125, .095], .04), .06) - .018
    vee = lambda p: np.where(p[..., 2] > 0, .012 + .75 * np.clip(p[..., 1] - .97, 0, 1) - np.abs(p[..., 0]), -9.); vest = lambda p: smax(smax(vest0(p), np.maximum(.780 - p[..., 1], p[..., 1] - 1.165), .01), np.maximum(vee(p), .235 - p[..., 2] * .0 - np.hypot(1, 0) * 9), .008); stripe = lambda p: np.maximum(np.abs(vest(p)) - .007, np.minimum(np.abs(p[..., 1] - .870) - .020, np.abs(np.abs(p[..., 0]) - .125) - .019 + 9 * (p[..., 1] < .87)))
    hemv = lambda p: np.maximum(np.abs(vest(p)) - .010, np.minimum(np.abs(p[..., 1] - .789) - .010, np.abs(vee(p) + .008) - .009)); watch = lambda p: np.minimum(ell(p, (-.105, .905, .265), (.040, .040, .016)), rope(p, [(-.105, .945, .265), (-.07, .925, .28), (-.02, .945, .278)], [.0075] * 3, .002)); dial = lambda p: ell(p, (-.105, .905, .275), (.030, .030, .012))
    # one leg: a signal post with a claw
    band_ = lambda y: np.abs(((y / .150) % 1) - .5) * .150 - .0375; post = lambda p: smax(cap(p, (0, .82, -.02), (0, .14, .0), .046, .036), .10 - p[..., 1], .006); paint_r = lambda p: np.maximum(np.abs(post(p)) - .005, np.maximum(band_(p[..., 1]), np.maximum(p[..., 1] - .70, .17 - p[..., 1])))
    knee = lambda p: np.minimum.reduce([smax(np.hypot(p[..., 0], p[..., 2] + .01) - .060, np.abs(p[..., 1] - y) - .018, .006) for y in (.44, .155)] + [L(p - V(0, .44, .04)) - .028])
    foot = lambda p: smin(L(p - V(0, .155, .0)) - .046, np.minimum.reduce([chain(p, [(0, .155, 0), (.12 * np.sin(a), .170, .12 * np.cos(a)), (l * np.sin(a), .125, l * np.cos(a))], [.034, .030, .024], .01) for a, l in ((0., .225), (.95, .195), (-.95, .195), (np.pi, .165))]), .02); claw = lambda p: np.minimum.reduce([cap(p, (l * np.sin(a), .125, l * np.cos(a)), ((l + .055) * np.sin(a), .070, (l + .055) * np.cos(a)), .020, .004) for a, l in ((0., .225), (.95, .195), (-.95, .195), (np.pi, .165))])
    fluff = lambda p: smax(smin(ell(p, (0, .755, -.02), (.125, .105, .125)), ell(p, (0, .68, -.02), (.080, .075, .080)), .04) - .010 * np.sin(ang(p) * 9 + p[..., 1] * 20), p[..., 1] - .84, .02)
    # it stands on a length of track
    sleeper = lambda p: np.minimum(block(p, (0, .030, .10), (.40, .032, .070), .012), block(p, (0, .030, -.14), (.40, .032, .070), .012)) - .003 * np.sin(p[..., 1] * 160 + 3 * np.sin(p[..., 0] * 7)); rail = lambda p: np.minimum.reduce([block(p, (0, .070, 0), (.048, .010, .32), .005), block(p, (0, .092, 0), (.013, .022, .32), .004), block(p, (0, .115, 0), (.028, .014, .32), .008)]); bolt = lambda p: np.minimum.reduce([smax(np.hypot(p[..., 0] - x, p[..., 2] - z) - .017, np.abs(p[..., 1] - .078) - .014, .004) for x in (-.075, .075) for z in (.10, -.14)])
    # its wings are the signal: one says stop, the other go
    WL, WR = (V(.215, 1.055, .0), unit(.985, .17, .10)), (V(-.215, 1.055, .0), unit(-.62, .78, .10))
    def frame(p, w): o, u = w; n = unit(0, 0, 1); n = n - u * (n @ u); n = n / np.linalg.norm(n); v = np.cross(n, u) * (1 if u[0] > 0 else -1); q = p - o; return q @ u, q @ v, q @ n        # along the arm, up from it, out of it
    both = lambda p, g: np.minimum(g(*frame(p, WL)), g(*frame(p, WR)))
    boardf = lambda s, v, n: smax(np.maximum.reduce([.20 - s, s - .735 + .55 * (.075 - np.abs(v)), np.abs(v) - .062 - .030 * np.clip((s - .2) / .5, 0, 1)]), np.abs(n) - .016, .008); board = lambda p: both(p, boardf); chev = lambda p: both(p, lambda s, v, n: np.maximum(np.maximum(boardf(s, v, n) - .004, np.abs(np.abs(n) - .017) - .005), np.abs(s - .600 + .55 * (.075 - np.abs(v))) - .030))
    armf = lambda s, v, n: np.minimum(np.where(s < .3, np.hypot(np.hypot(v, n) - 0, np.maximum(-s, 0)) - .052 + .05 * np.clip(s, 0, .3), 9.), 9.); arm = lambda p: both(p, armf)
    specs = lambda p: both(p, lambda s, v, n: np.minimum(np.maximum(np.minimum(np.abs(np.hypot(s - .145, v - .062) - .046), np.abs(np.hypot(s - .145, v + .062) - .046)) - .012, np.abs(n - .035) - .016), np.maximum(np.hypot(s - .145, v) - .030, np.abs(n - .045) - .012)))
    glassf = lambda k: lambda p: both(p, lambda s, v, n: smax(np.hypot(s - .145, v - k * .062) - .040, np.abs(n - .035) - .012, .006))
    def quills(p):
        def g(s, v, n):
            d = np.full(s.shape, 9., np.float32)
            for i in range(8): a = .235 + .062 * i; l = .200 - .012 * abs(i - 3); t = np.clip((-.045 - v) / l, 0, 1); d = np.minimum(d, smax(np.maximum(np.abs(s - a + .16 * (v + .05) * -.6) - .034 * np.sqrt(np.clip(1 - t ** 3, 0, 1)) - .002, np.maximum(-v - .045 - l, v + .058)), np.abs(n + .004 - .008 * (i % 2)) - .009, .006))
            return d
        return both(p, g)
    tipsq = lambda p: both(p, lambda s, v, n: np.maximum(np.abs(n + .005) - .024, 9 * (v > -.172) + 0 * s))
    qtip = lambda p: np.maximum(np.abs(quills(p)) - .004, both(p, lambda s, v, n: v + .172))
    TF = [(-.55, .52), (-.28, .60), (0., .64), (.28, .60), (.55, .52)]; TO = V(0, .90, -.36)
    tailp = [[tuple(map(float, TO)), tuple(map(float, TO + V(np.sin(a) * l * .5, .10, -np.cos(a) * l * .5))), tuple(map(float, TO + V(np.sin(a) * l, .02, -np.cos(a) * l)))] for a, l in TF]
    tail = lambda p: np.minimum.reduce([leaf(p, q, .060, (1, 0, 0), .010) for q in tailp]); tail_v = lambda p: np.minimum.reduce([ell(p, V(*q[2]) * .86 + V(*q[1]) * .14 + V(0, .020, 0), (.032, .020, .048)) for q in tailp])
    # the bucket of sand
    hook = WL[0] + WL[1] * .640 + V(0, -.085, .0); BC = hook + V(0, -.330, .0); br = lambda q: np.hypot(q[..., 0], q[..., 2]); wb = lambda q: .098 + .22 * (q[..., 1] + .10)
    bucket = lambda p: (lambda q: smax(smax(br(q) - wb(q), np.abs(q[..., 1]) - .105, .008), -np.maximum(br(q) - wb(q) + .012, -.09 - q[..., 1]), .004))(p - BC); hoops = lambda p: (lambda q: np.minimum.reduce([np.hypot(br(q) - .144, q[..., 1] - .104) - .010, np.hypot(br(q) - .080, q[..., 1] + .102) - .010, np.maximum(np.hypot(np.hypot(q[..., 0], (q[..., 1] - .10) * .75) - .142, q[..., 2]) - .0075, .10 - q[..., 1]), cap(q, (0, .285, 0), (0, .40, 0), .008)]))(p - BC)
    sand = lambda p: (lambda q: np.maximum(br(q) - wb(q) + .010, np.abs(q[..., 1] - .075 - .045 * np.clip(1 - br(q) / .11, 0, 1)) - .012))(p - BC); word = glyph("FIRE", .052, DEJAVU, 2, 160); letters = lambda p: (lambda q: np.maximum(np.abs(br(q) - wb(q)) - .006, word(np.arctan2(q[..., 0], q[..., 2]) * .115, q[..., 1] + .005)) + np.where((q[..., 2] < 0) | (np.abs(np.arctan2(q[..., 0], q[..., 2])) > 1.0), 9., 0))(p - BC)
    whistle = lambda p: np.minimum(rope(sx(p), [(.0, 1.095, .322), (.06, 1.20, .262), (.085, 1.27, .16), (.05, 1.30, .07)], [.0085] * 4, .002), np.minimum(rod(p, (-.050, 1.075, .325), (.012, 1.075, .325), .013), smax(np.hypot(p[..., 0] - .020, p[..., 1] - 1.066) - .026, np.abs(p[..., 2] - .325) - .016, .006)))
    B = BASE(.80, 1.44, tuple(map(float, WL[0])), (.0, .80, 0))[:5] + bone_of(("tail_1", 1, tuple(TO)), ("bucket", 3, tuple(hook)))
    def fl(v): h = ss(1.28, 1.48, v[:, 1]); return {"head": h, "body": 1 - h}
    HB = ((-.15, 1.42, -.08), (.15, 1.70, .27)); BK = (tuple(BC - V(.17, .13, .17)), tuple(BC + V(.17, .42, .17))); W = ((-.86, .84, -.12), (1.02, 1.80, .18))
    P = {"feather": (body, (-.25, .70, -.46), (.25, 1.70, .32), .0088, fl), "mark": (marks, (-.25, .74, -.46), (.25, 1.07, .28), .0062, "body"), "ringn": (ringn, (-.1, 1.38, -.06), (.1, 1.49, .24), .0050, "head"), "crown": (cap_, *HB, .0055, "head"), "crest": (crest, (-.21, 1.62, -.22), (.21, 1.88, .12), .0056, "head"), "beak": (beak, (-.08, 1.47, .12), (.08, 1.62, .63), .0056, "head"), "vest": (vest, (-.27, .76, -.36), (.27, 1.19, .33), .0078, "body"), "stripe": (stripe, (-.27, .76, -.36), (.27, 1.19, .33), .0060, "body"), "hem": (hemv, (-.27, .76, -.36), (.27, 1.19, .33), .0058, "body"),
         "watch": (watch, (-.16, .85, .23), (.01, .97, .31), .0042, "body"), "dial": (dial, (-.15, .86, .25), (-.06, .95, .30), .0038, "body"), "fluff": (fluff, (-.15, .59, -.17), (.15, .85, .13), .0072, "root"), "post": (post, (-.07, .08, -.08), (.07, .86, .06), .0068, "root"), "paint": (paint_r, (-.07, .08, -.08), (.07, .86, .06), .0052, "root"), "knee": (knee, (-.08, .13, -.08), (.08, .48, .08), .0055, "root"), "foot": (foot, (-.23, .08, -.21), (.23, .22, .27), .0062, "root"), "claw": (claw, (-.26, .05, -.25), (.26, .16, .31), .0052, "root"),
         "sleeper": (sleeper, (-.43, -.01, -.23), (.43, .075, .19), .0085, "root"), "rail": (rail, (-.06, .05, -.34), (.06, .14, .34), .0060, "root"), "bolt": (bolt, (-.10, .05, -.17), (.10, .10, .13), .0045, "root"), "wing": (arm, *W, .0085, "arm_"), "quill": (quills, *W, .0074, "arm_"), "qtip": (qtip, *W, .0062, "arm_"), "board": (board, *W, .0072, "arm_"), "chevron": (chev, *W, .0056, "arm_"), "specs": (specs, *W, .0060, "arm_"), "lamp_r": (glassf(1), *W, .0062, "arm_"), "lamp_g": (glassf(-1), *W, .0062, "arm_"),
         "tail": (tail, (-.42, .82, -1.06), (.42, 1.08, -.30), .0068, "tail_1"), "tail_v": (tail_v, (-.42, .82, -1.06), (.42, 1.08, -.30), .0056, "tail_1"), "bucket": (bucket, *BK, .0060, "bucket"), "steel": (hoops, *BK, .0046, "bucket"), "sand": (sand, *BK, .0060, "bucket"), "word": (letters, *BK, .0038, "bucket"), "whistle": (whistle, (-.10, 1.02, .04), (.10, 1.32, .36), .0044, "body")}
    look = dict(eye=(.072, 1.585, .034, .042), iris=((170, 96, 20), (255, 226, 110)), ink=(28, 30, 60), lid=((44, 120, 170, 255), .52), tilt=.008, cheek=(.100, 1.522, (255, 130, 120)), brow=((226, 66, 56), 1.640, .008, .011), mouth=(1., "none"), depth=(.10, .32))
    make("semafang", B, P, (head0, (-.122, .122), (1.485, 1.660), look, "head", .0035), .42)

# ---- Two ideas from the owner: a smiling blob with an elastic arm, and a cube that keeps a straight face and throws bananas ---
def drawn(name, x, y, paint_):
    """Draws the three frames of a face (open, blinking, happy) by hand. paint_(kind, line, oval, pie) gets brushes that work in the head's own units."""
    W, k = 1024, 2; H = int(W * (y[1] - y[0]) / (x[1] - x[0])) // 4 * 4; out = Image.new("RGBA", (W, H * 3)); u = W * k / (x[1] - x[0]); P_ = lambda a, b: ((a - x[0]) * u, (y[1] - b) * u)
    for i, kind in enumerate(("open", "blink", "happy")):
        im = Image.new("RGBA", (W * k, H * k), (50, 34, 40, 0)); d = ImageDraw.Draw(im)
        def oval_(cx, cy, rx, ry, c): d.ellipse([*P_(cx - rx, cy + ry), *P_(cx + rx, cy - ry)], fill=c)
        def line(pts, c, w):
            q = [P_(*a) for a in pts]; d.line(q, fill=c, width=int(w * u), joint="curve"); r = w * u / 2
            for a, b in q: d.ellipse([a - r, b - r, a + r, b + r], fill=c)
        def pie(cx, cy, rx, ry, c): d.pieslice([*P_(cx - rx, cy + ry), *P_(cx + rx, cy - ry)], 0, 180, fill=c)
        paint_(kind, line, oval_, pie); out.paste(im.resize((W, H), Image.LANCZOS), (0, H * i))
    out.save(OUT / f"{name}_face.png")
BLANK = dict(eye=(9., 9., .01, .01), iris=((0, 0, 0), (0, 0, 0)), ink=(50, 34, 40), mouth=(9., "none"))

def smilastic():
    blob = lambda p: smin(smin(ell(p, (0, .390, 0), (.390, .360, .350)), ell(p, (0, .16, .0), (.450, .165, .410)), .12), rope(p, [(0, .68, -.02), (.02, .80, -.03), (.09, .885, -.04), (.165, .875, -.04)], [.150, .080, .046, .034], .04), .10)
    rim = lambda p: smax(r2(p, 1.08) - .500 - .060 * np.sin(ang(p) * 5 + .7) - .025 * np.sin(ang(p) * 9), np.abs(p[..., 1] - .012) - .034, .030)
    SR, SL = [(-.27, .42, .06), (-.43, .37, .15), (-.55, .40, .28)], [(.27, .42, .04), (.45, .43, .06), (.555, .56, .08)]
    FR, FL = V(-.575, .425, .345), V(.575, .665, .09)
    fists = lambda p: np.minimum(smin(L(p - FR) - .118, cap(p, tuple(FR + V(.07, .05, -.01)), tuple(FR + V(.095, .125, .02)), .042, .036), .03), smin(L(p - FL) - .098, dots([(tuple(FL + V(-.075, .075, .01)), .042), (tuple(FL + V(-.005, .105, .01)), .044), (tuple(FL + V(.070, .080, .01)), .042), (tuple(FL + V(-.105, -.005, .03)), .038)])(p), .03))
    arms = lambda p: np.minimum(chain(p, SR, [.080, .066, .062], .03), chain(p, SL, [.080, .066, .060], .03))
    goo = lambda p: smax(smin(smin(blob(p), rim(p), .09), smin(arms(p), fists(p), .05), .06), -p[..., 1], .008)
    drops = dots([((.56, .035, .33), .040), ((-.40, .030, .46), .032), ((-.60, .028, -.12), .036)])
    B = BASE(.10, .30, (.27, .42, .04), (.15, .08, .0)) + bone_of(("fist", 4, tuple(FR)), ("tip", 2, (.02, .74, -.03)))
    def w(v):                                      # the arm belongs to the fist more and more towards its end, so it stretches like rubber
        r_ = (v[:, 0] < -.29) & (v[:, 1] > .24) | ((v[:, 0] < -.25) & (v[:, 2] > .22) & (v[:, 1] > .24)); s = (v - V(*SR[0])) @ (FR - V(*SR[0])) / float((FR - V(*SR[0])) @ (FR - V(*SR[0]))); near = np.maximum(1 - ss(.075, .105, chain(v, [*SR, tuple(FR)], [.001] * 4, .001)), 1 - ss(.19, .24, np.linalg.norm(v - FR, axis=1))); f = r_ * near * np.clip((s - .30) / .50, 0, 1); l = ss(.36, .44, v[:, 0]) * ss(.30, .38, v[:, 1]); t = ss(.74, .84, v[:, 1]) * (np.abs(v[:, 0]) < .3); h = ss(.05, .30, v[:, 1]) * (1 - f) * (1 - l) * (1 - t)
        return {"fist": f, "arm_l": l, "tip": t * (1 - f) * (1 - l), "head": h, "root": np.clip(1 - f - l - t * (1 - f) * (1 - l) - h, 0, 1)}
    X, Y = (-.260, .260), (.225, .625)
    P = {"goo": (goo, (-.74, -.01, -.52), (.74, .95, .54), .0110, w), "goo_b": (drops, (-.66, -.01, -.18), (.62, .09, .52), .0080, "root")}
    make("smilastic", B, P, (blob, X, Y, {**BLANK, "depth": (.05, .60)}, "head", .005))
    ink = (58, 34, 30, 255)
    def face(kind, line, oval_, pie):
        for m in (-1, 1):
            if kind == "open": oval_(m * .088, .505, .030, .056, ink); oval_(m * .088 - .008, .530, .010, .016, (255, 255, 255, 255))
            elif kind == "blink": line([(m * .088 - .032, .495), (m * .088 + .032, .495)], ink, .014)
            else: line([(m * .088 + .036 * np.cos(a), .485 + .040 * np.sin(a)) for a in np.linspace(0, np.pi, 14)], ink, .015)
            oval_(m * .185, .405, .036, .022, (255, 150, 80, 255))
        if kind == "happy": pie(0, .405, .135, .130, ink); pie(0, .390, .112, .098, (226, 70, 70, 255)); oval_(0, .318, .060, .026, (255, 150, 130, 255))
        else:
            line([(.150 * np.cos(a), .425 + .125 * np.sin(a)) for a in np.linspace(np.pi * 1.06, np.pi * 1.94, 30)], ink, .017)
            for m in (-1, 1): line([(m * .162, .420), (m * .132, .390)], ink, .015)
    drawn("smilastic", X, Y, face)

def cubanana():
    cube = lambda p: block(p, (0, .500, 0), (.330, .330, .330), .075); legs = lambda p: smin(cap(sx(p), (.150, .20, .0), (.150, .07, .0), .060, .060), smax(ell(sx(p), (.155, .040, .035), (.085, .050, .115)), .002 - p[..., 1], .01), .03)
    SR, SL = [(-.315, .46, .05), (-.430, .42, .10), (-.470, .53, .20)], [(.315, .46, .03), (.425, .38, .05), (.440, .27, .09)]; HR, HL = V(-.478, .585, .225), V(.442, .235, .100)
    arms = lambda p: np.minimum(smin(chain(p, SR, [.054, .050, .050], .02), L(p - HR) - .070, .02), smin(chain(p, SL, [.054, .050, .050], .02), L(p - HL) - .068, .02))
    # a banana: a bent line, five-sided, with dark ends
    C = HR + V(-.02, .05, .085); K = [tuple(map(float, C + V(-.05 + .175 * (1 - np.cos(a)) * 1.25 - .0, .245 * np.sin(a), .03 * np.cos(a)))) for a in np.linspace(-1.15, 1.10, 9)]
    def curve(p, R):
        q = smooth(K, 3); return chain(p, q, np.interp(np.linspace(0, 1, len(q)), [0, .10, .30, .55, .80, .93, 1], R).tolist(), .004)
    ridge = lambda p: -.0035 * np.cos(5 * np.arctan2(p[..., 2] - C[2], p[..., 0] - C[0] - .02 - 2.8 * (p[..., 1] - C[1]) ** 2)); banana = lambda p: curve(p, [.022, .040, .060, .064, .054, .028, .018]) + ridge(p)
    ends = lambda p: np.minimum(cap(p, K[-1], tuple(map(float, V(*K[-1]) + V(.035, .055, 0))), .020, .024), L(p - V(*K[0])) - .026); spots = lambda p: np.maximum(np.abs(banana(p)) - .004, np.minimum.reduce([L((p - C - V(x, y, z)) * V(1, .55, .6)) - s for x, y, z, s in ((-.075, .06, .06, .016), (-.02, -.10, .10, .013), (-.10, -.04, .05, .010), (-.01, .13, .08, .011), (-.10, .0, -.05, .015), (-.06, -.09, -.01, .010), (-.05, .0, .10, .009))]))
    B = BASE(.22, .30, (.315, .46, .03), (.150, .20, 0)) + bone_of(("banana", 4, tuple(C)))
    X, Y = (-.225, .225), (.400, .660); BB = (tuple(C - V(.20, .32, .13)), tuple(C + V(.30, .36, .16)))
    P = {"cube": (cube, (-.35, .15, -.35), (.35, .85, .35), .0110, "body"), "leg": (legs, (-.26, -.005, -.10), (.26, .28, .17), .0075, "leg_"), "arm": (arms, (-.57, .15, -.04), (.53, .68, .32), .0075, "arm_"), "banana": (banana, *BB, .0060, "banana"), "stem": (ends, *BB, .0050, "banana"), "spot": (spots, *BB, .0045, "banana")}
    make("cubanana", B, P, (cube, X, Y, {**BLANK, "depth": (.10, .50)}, "body", .004), .5)
    def face(kind, line, oval_, pie):              # it never changes, except for a blush when it is happy
        ink = (52, 48, 66, 255); w = .012 if kind == "blink" else .020
        for m in (-1, 1): line([(m * .120 - .034, .575), (m * .120 + .034, .575)], ink, w)
        line([(-.032, .490), (.032, .490)], ink, .016)
        if kind == "happy":
            for m in (-1, 1): oval_(m * .165, .515, .034, .018, (255, 160, 170, 255))
    drawn("cubanana", X, Y, face)

ALL_ = dict(cubanana=cubanana, smilastic=smilastic, semafang=semafang, mulanterna=mulanterna, amabrella=amabrella, botolero=botolero, dorotaro=dorotaro, curumico=curumico, penghewn=penghewn, cucalma=cucalma)

if __name__ == "__main__":
    for n in sys.argv[1:] or ALL_: ALL_[n]()

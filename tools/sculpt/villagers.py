"""Dresses three CC0 VRoid samples as the first villagers: long skirts, work clothes and the tools of their trade.

Olla keeps the inn (body "Vivi"), Tamsin keeps the monsters ("Sendagaya Shibu"), Wenna looks after the spring ("Sendagaya Shino").
Usage: python tools/sculpt/villagers.py <folder with the samples> [olla] [tamsin] [wenna]
"""
import people, sculpt
from people import *
mesh = lambda f, lo, hi, h: thin(f, sculpt.mesh(f, lo, hi, h), .3)
split = lambda f, boxes, h: thin(f, people.split(f, boxes, h), .3)

def shell(p, top, bottom, a, b, folds=9, deep=.05, thick=.007, open_front=0.):
    """A skirt: a = (half width, half depth) at the top, b at the bottom."""
    t = np.clip((top - p[..., 1]) / (top - bottom), 0, 1.1); th = np.arctan2(p[..., 0], -(p[..., 2] + .012)); f = 1 + deep * t * np.sin(th * folds + 1.3 * np.sin(th * 2))
    e, _ = ering(p, 0, (a[0] + (b[0] - a[0]) * t ** .8) * f, (a[1] + (b[1] - a[1]) * t ** .8) * f); d = np.abs(e) - thick
    d = smax(d, bottom + .012 * np.sin(th * folds) - p[..., 1], .006); d = smax(d, p[..., 1] - top, .006)
    return (smax(d, (open_front - np.abs(th)) * .15, .006) if open_front else d), e, th, t
def band(p, y, rx, rz, h, t=.009): e, _ = ering(p, 0, rx, rz); return smax(np.abs(e) - t, np.abs(p[..., 1] - y) - h, .006)
def bow(p, c, s):
    q = (p - V(*c)) / s; a = np.stack([np.abs(q[..., 0]), q[..., 1], q[..., 2]], -1); d = ell(a, (.055, .018, 0), (.052, .034, .018)); d = np.minimum(d, L(q) - .021)
    return np.minimum(d, cap(a, (.008, -.01, 0), (.050, -.10, .004), .010, .018)) * s
def arm(p, y, x0, x1, r0, r1, z=.004):
    """A sleeve or cuff round both arms, from x0 to x1."""
    s = sx(p); t = np.clip((s[..., 0] - x0) / (x1 - x0), 0, 1); r = np.hypot(s[..., 1] - y + (r1 - r0) * t * .35, s[..., 2] - z)
    return smax(np.abs(r - r0 - (r1 - r0) * t ** 1.4) - .006, np.maximum(x0 - s[..., 0], s[..., 0] - x1), .006)
def drop(p, c, r): q = p - V(*c); return smin(L(q) - r, cap(q, (0, 0, 0), (0, r * 2.1, 0), r * .75, r * .12), r * .4)

# Olla: a long brick-red skirt under her dress, a scarf in her hair and a ladle at her side
def olla():
    hair = lambda p, g: ell(p, (0, 1.283, .022), (.131 + g, .136 + g, .137 + g)); plane = lambda p: (p[..., 1] - 1.375) * .55 + (p[..., 2] + .035) * .83
    scarf = lambda p: np.minimum(np.maximum(np.abs(hair(p, .0)) - .006, np.maximum(np.abs(plane(p)) - .024, 1.262 - p[..., 1])), bow(p, (.0, 1.424, -.022), .55))
    def ladle(p): q = p - V(-.150, .800, -.03); d = cap(q, (0, .05, 0), (-.020, -.135, -.005), .0065, .0065); b = q - V(-.022, -.155, -.005); d = np.minimum(d, np.maximum(np.abs(L(b) - .030) - .004, b[..., 1] - .008)); return np.minimum(d, np.hypot(np.hypot(q[..., 0], q[..., 1] - .062) - .012, q[..., 2]) - .004)
    skirt = lambda p: shell(p, .70, .115, (.145, .125), (.225, .215), 11)[0]
    def hem(p): _, e, th, t = shell(p, .70, .115, (.145, .125), (.225, .215), 11); return np.maximum(np.abs(e) - .0105, np.abs(p[..., 1] - .185 - .012 * np.sin(th * 11)) - .012)
    s = ((-.29, .09, -.29), (.29, .72, .27)); return {"skirt": mesh(skirt, *s, .007), "hem": mesh(hem, *s, .006), "scarf": mesh(scarf, (-.17, 1.24, -.13), (.17, 1.47, .20), .0045), "ladle": mesh(ladle, (-.23, .59, -.08), (-.10, .90, .02), .0035)}
# Tamsin: work trousers, a leather apron, long gloves, goggles and a bag of treats
def tamsin():
    def trousers(p):
        s = sx(p); y = p[..., 1]; r = .092 + .012 * np.sin(np.clip((y - .28) / .55, 0, 1) * np.pi); c = .072 - .010 * np.clip((.8 - y) / .5, 0, 1); z = -.004 + .030 * np.clip((.75 - y) / .45, 0, 1)
        r = r - .030 * np.clip((.56 - y) / .16, 0, 1); leg = np.hypot(s[..., 0] - c, s[..., 2] - z) - r - .005 * np.sin(y * 52 + s[..., 2] * 20); leg = np.maximum(leg, .385 - y); hip, _ = ering(p, 0, .160, .118, -.018); hip = np.maximum(hip, .80 - y); return np.maximum(smin(leg, hip, .06), y - 1.03)
    def apron(p):
        e, th = ering(p, 0, .150 + .055 * np.clip((1.02 - p[..., 1]) / .6, 0, 1), .150 + .045 * np.clip((1.02 - p[..., 1]) / .6, 0, 1)); y = p[..., 1]; wide = np.where(y > 1.02, .62, 1.25 - .25 * np.clip((.55 - y) * 6, 0, 1)); d = np.maximum(np.abs(e) - .0075, (np.abs(th) - wide) * .15)
        return smax(d, np.maximum(.44 + .05 * th ** 2 - y, y - 1.225), .008)
    def straps(p):
        s = sx(p); d = band(p, 1.015, .162, .148, .019, .011); f = np.clip((1.33 - s[..., 1]) / .12, 0, 1); return np.minimum(d, np.maximum(np.abs((np.hypot((s[..., 1] - 1.19) / .150, (s[..., 2] + .032) / .110) - 1) * .115) - .006, np.maximum(np.abs(s[..., 0] - .062 - .022 * f) - .013, 1.19 - s[..., 1])))
    def pocket(p): e, th = ering(p, 0, .150 + .055 * np.clip((1.02 - p[..., 1]) / .6, 0, 1), .150 + .045 * np.clip((1.02 - p[..., 1]) / .6, 0, 1)); return smax(np.abs(e) - .0135, np.maximum((np.abs(np.abs(th) - .48) - .33) * .16, np.abs(p[..., 1] - .84) - .055), .006)
    gloves = lambda p: np.minimum(arm(p, 1.263, .385, .535, .058, .044), arm(p, 1.263, .375, .400, .064, .062))
    def bag(p): d = box(p, (.212, .90, .01), (.040, .070, .085), .025); return np.minimum(d, box(p, (.224, .945, .01), (.040, .035, .090), .018))
    def treats(p): return np.minimum.reduce([ell(p, c, (.021, .030, .021)) for c in ((.205, .985, -.045), (.215, .99, .0), (.200, .985, .045), (.232, .982, .03))])
    hair = lambda p: ell(p, (0, 1.478, .012), (.117, .140, .127))
    goggle_strap = lambda p: np.maximum(np.abs(hair(p)) - .006, np.abs((p[..., 1] - 1.543) + (p[..., 2]) * .10) - .013)
    def lens(p, r0, r1, deep): s = sx(p) - V(.043, 1.547, -.110); n = V(.18, .34, -.92); n = n / L(n); h = s @ n; r = L(s - h[..., None] * n); return np.maximum(np.maximum(r - r1, r0 - r), np.abs(h - .004) - deep)
    rims = lambda p: np.minimum(lens(p, .026, .037, .016), cap(p, (-.012, 1.549, -.118), (.012, 1.549, -.118), .006)); glass = lambda p: lens(p, -1, .028, .009)
    b = split(lambda p: boot(p + V(.012, 0, -.012)), [((-.09, .06, -.09), (.19, .44, .19))], .0065); g = ((-.13, 1.49, -.15), (.13, 1.60, .16)); a = ((-.25, .40, -.24), (.25, 1.25, .02))
    return {"trousers": mesh(trousers, (-.22, .24, -.16), (.22, 1.05, .16), .007), "apron": mesh(apron, *a, .0065), "straps": mesh(straps, (-.19, .97, -.18), (.19, 1.37, .15), .0055), "pocket": mesh(pocket, *a, .006), "gloves": split(gloves, [((-.55, 1.17, -.08), (-.36, 1.35, .09)), ((.36, 1.17, -.08), (.55, 1.35, .09))], .0055),
            "bag": mesh(bag, (.15, .81, -.10), (.28, 1.0, .12), .006), "treats": mesh(treats, (.17, .94, -.08), (.27, 1.04, .08), .005), "goggle_strap": mesh(goggle_strap, *g, .0045), "goggles": mesh(rims, *g, .004), "lenses": mesh(glass, *g, .0045), "boot_r": b, "boot_l": mirror(b)}
# Wenna: a long robe in two layers with wide sleeves, a shawl and a brooch with a drop of glass
def wenna():
    robe = lambda p: shell(p, 1.085, .075, (.132, .116), (.250, .235), 9, .06)[0]; over = lambda p: shell(p, 1.090, .47, (.146, .131), (.250, .234), 7, .03, .007, .62)[0]
    def trim(p): _, e, th, t = shell(p, 1.090, .47, (.146, .131), (.250, .234), 7, .03, .007, .62); w = .012 * np.sin(th * 7); d = np.maximum(np.abs(e) - .0105, np.maximum(np.abs(p[..., 1] - .505 - w) - .014, (.60 - np.abs(th)) * .15)); return np.minimum(d, np.maximum(np.maximum(np.abs(e) - .0105, np.abs(np.abs(th) - .68) * .18 - .012), np.maximum(.485 - p[..., 1], p[..., 1] - 1.085)))
    def waves(p): _, e, th, t = shell(p, 1.085, .075, (.132, .116), (.250, .235), 9, .06); return np.maximum(np.abs(e) - .0105, np.abs(p[..., 1] - .175 - .022 * np.sin(th * 18)) - .008)
    sash = lambda p: np.minimum(band(p, 1.070, .162, .154, .038, .010), bow(p, (.0, 1.070, .150), 1.4))
    sleeves = lambda p: arm(p, 1.292, .205, .505, .058, .125); cuffs = lambda p: arm(p, 1.292, .488, .512, .120, .130)
    def shawl(p):
        y = p[..., 1]; t = np.clip((1.385 - y) / .20, 0, 1.2); th = np.arctan2(p[..., 0], -(p[..., 2] - .006)); e, _ = ering(p, 0, .062 + .155 * t ** .62, .062 + .095 * t ** .8, .006); low = 1.225 - .075 * np.exp(-(th / .5) ** 2) - .05 * np.exp(-((np.abs(th) - np.pi) / .7) ** 2)
        d = smax(np.abs(e + .006 * np.sin(th * 7 + y * 20)) - .0095, np.maximum(low - y, y - 1.372), .010); return smin(d, np.hypot(np.hypot(p[..., 0], p[..., 2] - .006) - .072, y - 1.368) - .017, .014)
    def fringe(p):
        y = p[..., 1]; t = np.clip((1.385 - y) / .20, 0, 1.2); th = np.arctan2(p[..., 0], -(p[..., 2] - .006)); e, _ = ering(p, 0, .062 + .155 * t ** .62, .062 + .095 * t ** .8, .006); low = 1.225 - .075 * np.exp(-(th / .5) ** 2) - .05 * np.exp(-((np.abs(th) - np.pi) / .7) ** 2); return np.maximum(np.abs(e) - .013, np.abs(y - low - .012) - .010)
    pendant = lambda p: drop(p, (0, 1.262, -.158), .021)
    def brooch(p): q = p - V(0, 1.272, -.146); return np.minimum(np.maximum(np.abs(np.hypot(q[..., 0], q[..., 1]) - .040) - .006, np.abs(q[..., 2]) - .010), cap(p, (-.045, 1.30, -.128), (.045, 1.30, -.128), .007))
    r = ((-.31, .05, -.31), (.31, 1.12, .29)); o = ((-.28, .44, -.27), (.28, 1.11, .25)); w = ((-.27, 1.10, -.20), (.27, 1.41, .20)); arms = [((-.53, 1.06, -.15), (-.18, 1.42, .16)), ((.18, 1.06, -.15), (.53, 1.42, .16))]
    return {"robe": mesh(robe, *r, .008), "waves": mesh(waves, *r, .006), "over": mesh(over, *o, .008), "trim": mesh(trim, *o, .006), "sash": mesh(sash, (-.19, .85, -.18), (.19, 1.17, .20), .0055), "sleeves": split(sleeves, arms, .007), "cuffs": split(cuffs, arms, .0055), "shawl": mesh(shawl, *w, .0065), "fringe": mesh(fringe, *w, .0055), "pendant": mesh(pendant, (-.04, 1.22, -.20), (.04, 1.33, -.12), .0035), "brooch": mesh(brooch, (-.07, 1.21, -.18), (.07, 1.34, -.10), .0035)}

WHERE = {"legs": ("skirt", "hem", "robe", "waves", "over", "trim", "trousers", "apron", "pocket"), "hips": ("ladle", "bag", "treats", "sash"), "head": ("scarf", "goggle_strap", "goggles", "lenses"), "arms": ("sleeves", "cuffs", "gloves")}
CAST = {"olla": ("Vivi", olla), "tamsin": ("Sendagaya_Shibu", tamsin), "wenna": ("Sendagaya_Shino", wenna)}
JOINTS = ["C_Hips", "C_UpperChest", "C_Head", "L_UpperLeg", "R_UpperLeg", "L_LowerLeg", "R_LowerLeg", "L_UpperArm", "R_UpperArm", "L_LowerArm", "R_LowerArm"]; PARENT = [None, 0, 1, 0, 0, 3, 4, 1, 1, 7, 8]
def skeleton(j):
    up = {c: i for i, x in enumerate(j["nodes"]) for c in x.get("children", [])}; at = {}
    for i, x in enumerate(j["nodes"]):
        t, k = np.zeros(3), i
        while k is not None: t += j["nodes"][k].get("translation", [0, 0, 0]); k = up.get(k)
        at[x.get("name")] = t
    return [("J_Bip_" + n, PARENT[i], tuple(at["J_Bip_" + n])) for i, n in enumerate(JOINTS)]
def weigher(bones):
    hip, knee, elbow, chest = bones[0][2][1], bones[5][2][1], abs(bones[9][2][0]), bones[1][2][1]
    def weights(part, v):
        W = np.zeros((len(v), len(bones)), np.float32); x, y, z = v.T; r = np.clip(.5 + x / .10, 0, 1)
        if part in WHERE["legs"]:
            t = np.clip((hip - y) / (hip - knee), 0, 1); hard = 1. if part == "trousers" else .55; W[:, 0] = 1 - t * hard; k = np.clip((knee + .04 - y) / .10, 0, 1) * (part == "trousers"); up = np.clip((y - hip - .08) / .15, 0, 1); W[:, 1] = up; W[:, 0] *= 1 - up
            W[:, 3], W[:, 4] = t * hard * (1 - r) * (1 - k), t * hard * r * (1 - k); W[:, 5], W[:, 6] = t * hard * (1 - r) * k, t * hard * r * k
        elif part in WHERE["hips"]: W[:, 0] = 1
        elif part in WHERE["head"]: W[:, 2] = 1
        elif part in WHERE["arms"]: k = np.clip((np.abs(x) - elbow + .03) / .06, 0, 1); W[:, 7], W[:, 9], W[:, 8], W[:, 10] = (x < 0) * (1 - k), (x < 0) * k, (x > 0) * (1 - k), (x > 0) * k
        elif part == "boot_l": W[:, 5] = 1
        elif part == "boot_r": W[:, 6] = 1
        elif part == "straps": W[:, 1] = y > hip + .15; W[:, 0] = y <= hip + .15
        else: W[:, 1] = 1
        o = np.argsort(-W, 1)[:, :4]; w = np.take_along_axis(W, o, 1); return o.astype(np.uint8), (w / w.sum(1, keepdims=True)).astype(np.float32)
    return weights
def recolour(img, green):
    """Turns the green of Olla's dress into another colour and leaves the cream, buttons and embroidery alone."""
    a = np.asarray(img.convert("RGBA")).astype(np.float32); r, g, b = a[..., 0], a[..., 1], a[..., 2]; m = np.clip((g - np.maximum(r, b * 1.25)) / 22 + .15, 0, 1)[..., None] * (g > 40)[..., None]
    y = np.clip(g / 215, 0, 1.1)[..., None]; a[..., :3] = a[..., :3] * (1 - m) + V(*green) * y * m; return Image.fromarray(np.clip(a, 0, 255).astype(np.uint8))

def dress(folder, who):
    sample, sculpt_it = CAST[who]; j, blob, img = read_vrm(pathlib.Path(folder) / f"{sample}.vrm"); bones = skeleton(j); write_glb(OUT / f"{who}_gear.glb", "Gear", sculpt_it(), bones, weigher(bones))
    if who == "olla": top = recolour(img["F00_002_Onepiece_01"], (236, 172, 74))
    elif who == "tamsin": top = tint(img["F00_001_Tops_01"], (70, 44, 40), (246, 214, 160), 1.5)
    else: top = tint(img["F00_001_Tops_01"], (40, 74, 96), (222, 240, 236), 1.6)
    top.resize((1024, 1024), Image.LANCZOS).save(OUT / f"{who}_top.png"); shoes = [n for n in img if n.endswith("Shoes_01")][0]; tint(img[shoes], (54, 32, 26), (196, 128, 84), 1.5).save(OUT / f"{who}_boots.png")
    eyes = {"olla": ((70, 34, 14), (255, 190, 90)), "tamsin": ((14, 60, 34), (170, 255, 130)), "wenna": ((16, 40, 90), (150, 236, 255))}[who]; iris = [n for n in img if "EyeIris" in n][0]; tint(img[iris], *eyes, 1.9).save(OUT / f"{who}_iris.png")
    slim(j, blob, {n for n in img if n.endswith(("Onepiece_01", "Tops_01", "Bottoms_01", "Shoes_01", "Accessory_01")) or "EyeIris" in n}, f"{who}_body.glb")
if __name__ == "__main__":
    for who in sys.argv[2:] or CAST: dress(sys.argv[1], who)

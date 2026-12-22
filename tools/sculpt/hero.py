"""Dresses the CC0 VRoid sample "HairSample_Male" as the hero, a wandering swordsman.

Sculpts a long pointed cape, blade-shaped armour and boots, and repaints the clothes, hair and eyes.
Usage: python tools/sculpt/hero.py <HairSample_Male.vrm>
"""
from people import *
DROP = .139     # his body above the knees sits this much lower than Rook's, whose measures the shapes use

# ---- cloth: everything here hangs, so it is sculpted as a thin curved sheet ----
def hem(x):
    """Three long points: the middle one lowest, each with a straight, cut edge."""
    k = np.abs(((x + .36) / .24) % 1 - .5) * 2      # 1 at the points, 0 between them
    return .42 + .17 * (1 - k) + .30 * np.abs(x) ** 1.3 - .05 * (x < -.12)
def sheet(p):
    x, y, z = p[..., 0], p[..., 1], p[..., 2]; t = np.clip(1.50 - y, 0, 1.2)
    f = .118 + t * .20 - .5 * np.clip(y - 1.47, 0, 1) + .020 * np.clip(t * 2.2, 0, 1.6) * np.sin(x * (30 - t * 11) + .6) - 1.15 * x * x * (1 - t * .45)
    return np.abs(z - f) * .78
def cape(p):
    x, y = p[..., 0], p[..., 1]; t = np.clip(1.50 - y, 0, 1.2)
    d = smax(sheet(p) - .0080, np.abs(x) - .168 - t * .20, .008); d = smax(d, y - 1.545 + .25 * np.abs(x), .008)
    return smax(d, hem(x) - y, .004)
def cape_trim(p):
    x, y = p[..., 0], p[..., 1]; t = np.clip(1.50 - y, 0, 1.2)
    edge = np.minimum(np.abs(y - hem(x) - .042) * .62 - .0110, np.abs(np.abs(x) - .168 - t * .20 + .030) - .0095)
    return np.maximum(np.maximum(sheet(p) - .0130, edge), np.maximum(np.maximum(np.abs(x) - .160 - t * .20, y - 1.44), hem(x) + .02 - y))
def yoke(p):
    """The rolled cloth that carries the cape over both shoulders to the clasp."""
    s = sx(p); s = s + np.stack([0 * s[..., 0], .0035 * np.sin(s[..., 0] * 70 + s[..., 2] * 60), 0 * s[..., 0]], -1); d = np.full(p.shape[:-1], 9., np.float32)
    path = [(.018, 1.455, -.166), (.075, 1.492, -.152), (.128, 1.552, -.095), (.150, 1.592, -.010), (.140, 1.560, .075), (.105, 1.500, .118)]
    for i, (a, b) in enumerate(zip(path, path[1:])): d = smin(d, cap(s, a, b, .0155 + .0045 * i, .0200 + .0045 * i), .016)
    return d
def skirt(p):
    """Two long pointed panels at the hips, open at the front and the back."""
    s = sx(p); t = np.clip(1.17 - p[..., 1], 0, 1); e, th = ering(s, 0, .192 + t * .17, .172 + t * .15)
    point = .70 + .30 * np.abs(th - 1.05)
    d = smax(np.abs(e) - .0075, (np.abs(th - 1.15) - .80) * .16, .008)
    return smax(smax(d, point - p[..., 1], .005), p[..., 1] - 1.180, .008)
def skirt_trim(p):
    s = sx(p); t = np.clip(1.17 - p[..., 1], 0, 1); _, th = ering(s, 0, .192 + t * .17, .172 + t * .15)
    return np.maximum(skirt(p) - .0045, np.abs(p[..., 1] - .70 - .30 * np.abs(th - 1.05) - .036) - .0100)

# ---- armour: every plate ends in a point ----
def leaf(p, at, out, wide, long, r, thick=.0065):
    """A curved plate that runs from `at` along `out` (in x and y) and narrows to a tip."""
    q = p - V(*at); u = q[..., 0] * out[0] + q[..., 1] * out[1]; n = -q[..., 0] * out[1] + q[..., 1] * out[0]; w = q[..., 2]
    k = np.clip(u / long, 0, 1); half = wide * (1 - k ** 1.7)
    d = np.abs(n + (w * w) / (2 * r) - .10 * long * k * k) - thick
    return np.maximum(d * .85, np.maximum(np.abs(w) - half, np.maximum(-u, u - long)) * .72)
def shoulder(p):
    d = leaf(p, (-.095, 1.646, -.008), (-.978, -.208), .086, .205, .115)
    d = np.minimum(d, leaf(p, (-.140, 1.614, -.008), (-.955, -.297), .092, .200, .110))
    return np.minimum(d, leaf(p, (-.185, 1.579, -.008), (-.930, -.368), .088, .180, .105))
def shoulder_edge(p):
    """The gold rim along the three plates."""
    d = np.full(p.shape[:-1], 9., np.float32)
    for at, out, wide, long, r in (((-.095, 1.646, -.008), (-.978, -.208), .086, .205, .115), ((-.140, 1.614, -.008), (-.955, -.297), .092, .200, .110), ((-.185, 1.579, -.008), (-.930, -.368), .088, .180, .105)):
        d = np.minimum(d, np.maximum(leaf(p, at, out, wide, long, r, .0125), -leaf(p, at, out, wide - .013, long - .026, r, .03)))
    return d
def vambrace(p):
    """Both forearms, with a fin that runs back past the elbow."""
    s = sx(p); a = np.hypot(s[..., 1] - 1.534, s[..., 2] + .012); x = s[..., 0]
    d = smax(np.abs(a - .067 + (x - .42) * .05) - .0070, np.abs(x - .490) - .092, .006)
    d = np.maximum(d, -(x - .398 + np.abs(s[..., 2] + .012) * .55))
    fin = np.maximum(np.abs(s[..., 2] + .012) - .0075 * np.clip((x - .27) / .10, .25, 1), np.maximum(.285 + (1.655 - s[..., 1]) * .55 - x, np.maximum(x - .545, np.maximum(s[..., 1] - 1.578 - (.56 - x) * .22, 1.560 - s[..., 1]))) * .8)
    return np.minimum(d, fin)
def bands(p):
    s = sx(p); a = np.hypot(s[..., 1] - 1.534, s[..., 2] + .012); x = s[..., 0]
    d = np.full(p.shape[:-1], 9., np.float32)
    for c in (.450, .572): d = np.minimum(d, np.hypot(a - .072 + (x - .42) * .05, x - c) - .0085)
    return d
def greave(p):
    """A shin plate that rises to a point over the knee."""
    k = np.clip(np.abs(p[..., 0] - .052) / .085, 0, 1)
    return smax(smax(np.abs(shaft(p) - calf(p[..., 1]) - .015) - .0062, np.maximum(.165 + .05 * k - p[..., 1], p[..., 1] - .500 + .125 * k) * .9, .006), p[..., 2] - .004, .008)
def clasp(p):
    """A round clasp that holds the cape."""
    d = np.maximum(L((p - V(0, 1.462, -.186)) * V(1, 1, 1.0)) - .034, np.abs(p[..., 2] + .186) - .010)
    d = np.minimum(d, np.maximum(np.abs(np.hypot(p[..., 0], p[..., 1] - 1.462) - .034) - .006, np.abs(p[..., 2] + .186) - .014))
    return d
def wide_belt(p): return belt(np.stack([p[..., 0] * .90, p[..., 1], (p[..., 2] + .012) * .90 - .012], -1))
def buckle(p):
    q = p - V(0, 1.172, -.176); return np.maximum((np.abs(q[..., 0]) + np.abs(q[..., 1])) * .7071 - .030, np.abs(q[..., 2]) - .010)

BONES = [("J_Bip_C_Hips", None, (.001, 1.008, -.010)), ("J_Bip_C_UpperChest", 0, (.001, 1.305, -.002)), ("J_Bip_L_LowerArm", 1, (-.367, 1.394, -.006)), ("J_Bip_R_LowerArm", 1, (.368, 1.394, -.006)),
         ("J_Bip_L_UpperArm", 1, (-.147, 1.405, -.004)), ("J_Bip_L_LowerLeg", 0, (-.062, .577, .001)), ("J_Bip_R_LowerLeg", 0, (.062, .577, .001)), ("J_Bip_L_UpperLeg", 0, (-.084, .964, -.006)), ("J_Bip_R_UpperLeg", 0, (.086, .964, -.006))]
def weights(part, v):
    W = np.zeros((len(v), len(BONES)), np.float32); x = v[:, 0]
    if part in ("belt", "buckle"): W[:, 0] = 1
    elif part in ("vambrace", "bands"): W[:, 2] = x < 0; W[:, 3] = x >= 0
    elif part in ("shoulder", "shoulder_edge"): W[:, 1] = .55; W[:, 4] = .45
    elif part[:-2] in ("boot", "greave"): W[:, 5 if part[-1] == "l" else 6] = 1
    elif part in ("skirt", "skirt_trim"):
        t = np.clip((.98 - v[:, 1]) / .28, 0, 1) * .62; W[:, 0] = 1 - t; W[:, 7] = t * (x < 0); W[:, 8] = t * (x >= 0)
    else: W[:, 1] = 1
    o = np.argsort(-W, 1)[:, :4]; return o.astype(np.uint8), np.take_along_axis(W, o, 1)

def main(src):
    back = ((-.44, .36, -.10), (.44, 1.56, .42)); hips = ((-.33, .66, -.30), (.33, 1.20, .28)); left = ((-.42, 1.46, -.13), (-.07, 1.70, .12))
    arms = [((-.60, 1.44, -.10), (-.26, 1.68, .08)), ((.26, 1.44, -.10), (.60, 1.68, .08))]
    parts = {"cape": mesh(cape, *back, .0085), "cape_trim": mesh(cape_trim, *back, .0058), "yoke": mesh(yoke, (-.21, 1.41, -.21), (.21, 1.66, .18), .0055),
             "skirt": mesh(skirt, *hips, .0080), "skirt_trim": mesh(skirt_trim, *hips, .0055), "shoulder": mesh(shoulder, *left, .0045), "shoulder_edge": mesh(shoulder_edge, *left, .0032),
             "vambrace": split(vambrace, arms, .0045), "bands": split(bands, arms, .0045), "clasp": mesh(clasp, (-.06, 1.40, -.21), (.06, 1.52, -.16), .0040),
             "belt": mesh(wide_belt, (-.23, 1.06, -.21), (.23, 1.21, .18), .005), "buckle": mesh(buckle, (-.05, 1.12, -.20), (.05, 1.22, -.15), .004)}
    parts = {k: (m[0] - V(0, DROP, 0), *m[1:]) for k, m in parts.items()}
    for k, top in (("cape", 1.30), ("cape_trim", 1.30), ("skirt", .95), ("skirt_trim", .95)):   # how far each point hangs, for the wind
        v = parts[k][0]; parts[k] += (np.column_stack([v[:, 0], np.maximum(top - v[:, 1], 0)]).astype(np.float32),)
    b, g = mesh(boot, (-.06, .06, -.08), (.17, .44, .17), .0065), mesh(greave, (-.06, .14, -.09), (.17, .52, .02), .005)
    parts |= {"boot_r": b, "greave_r": g, "boot_l": mirror(b), "greave_l": mirror(g)}
    write_glb(OUT / "hero_gear.glb", "Gear", parts, BONES, weights)
    j, blob, img = read_vrm(src)
    tint(img["M00_006_01_Tops_01"], (96, 48, 22), (246, 190, 84), 1.05).resize((1024, 1024), Image.LANCZOS).save(OUT / "hero_top.png")
    tint(img["M00_001_01_Bottoms_01"], (26, 24, 40), (120, 114, 150), 1.7).save(OUT / "hero_trousers.png")
    tint(img["M00_001_01_Shoes_01"], (28, 22, 30), (140, 108, 112), 1.6).save(OUT / "hero_boots.png")
    tint(img["M00_000_00_EyeIris_00"], (18, 50, 34), (150, 255, 150), 1.9).save(OUT / "hero_iris.png")
    slim(j, blob, {"M00_006_01_Tops_01", "M00_001_01_Bottoms_01", "M00_001_01_Shoes_01", "M00_000_00_EyeIris_00"}, "hero_body.glb")
if __name__ == "__main__": main(sys.argv[1])

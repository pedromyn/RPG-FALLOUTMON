"""Dresses the CC0 VRoid sample "HairSample_Male" as the hero, a wandering swordsman.

Sculpts a long pointed cape, blade-shaped armour and boots, and repaints the clothes, hair and eyes.
The hard armour is fitted to the clothes with fitted.py. Usage: python tools/sculpt/hero.py <HairSample_Male.vrm>
"""
from fitted import *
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
# The plates below are shells at a small distance from the clothes, so nothing can poke through them. FIT holds those distances.
FIT = {}
def fit(body, also_boots):
    arm = body.only(body.weight("Arm", "Shoulder", "Hand") > .35)
    FIT["left"] = arm.skin((-.60, 1.24, -.12), (-.05, 1.50, .13), lambda p: yoke(p + V(0, DROP, 0)) + .006, fill=.045, soft=3.5); FIT["right"] = arm.skin((.36, 1.24, -.12), (.60, 1.50, .10), fill=.045, soft=3.)
    FIT["shin"] = body.only(body.weight("R_LowerLeg", "R_UpperLeg", "R_Foot") > .5).skin((-.03, .10, -.12), (.17, .62, .14), also_boots, fill=.03, soft=2.6)
def lame(p, i, more=0., edge=False):
    """One of the three pointed plates over the left shoulder."""
    x0, long, wide = ((.108, .165, .080), (.148, .163, .086), (.186, .152, .080))[i]; k = np.clip((-p[..., 0] - x0) / long, 0, 1); w = p[..., 2] - .002
    d = np.abs(FIT["left"](p) - (.030 - .007 * i) - .010 * k) - .0050 - more
    half = lambda e: np.maximum(np.maximum(np.abs(w) - (wide * (1 - k ** 1.8) - e), np.maximum(x0 + e * .3 + p[..., 0], -p[..., 0] - x0 - long + e * 2.0) * .8), 1.38 - p[..., 1])
    d = smax(d, half(0.), .004)
    return np.maximum(d, -half(.011)) if edge else d
def shoulder(p): return np.minimum(np.minimum(lame(p, 0), lame(p, 1)), lame(p, 2))
def shoulder_edge(p): return np.minimum(np.minimum(lame(p, 0, .0028, True), lame(p, 1, .0028, True)), lame(p, 2, .0028, True))
def sleeve(p): return np.where(p[..., 0] < 0, FIT["left"](p), FIT["right"](p)) if p[..., 0].min() < 0 < p[..., 0].max() else FIT["left" if p[..., 0].mean() < 0 else "right"](p)
def vambrace(p):
    """Both forearms, with a fin that runs back towards the elbow."""
    x = np.abs(p[..., 0]); e = sleeve(p); z = np.abs(p[..., 2])
    d = smax(np.abs(e - .0115) - .0055, np.abs(x - .490) - .078, .005); d = smax(d, .425 + .030 * np.clip(1 - z / .05, 0, 1) - x, .005)      # cut away at the elbow
    tall = .052 * np.clip((.560 - x) / .150, 0, 1) ** .8
    fin = np.maximum(np.maximum(np.abs(p[..., 2] + .004) - .0065, np.maximum(e - .010 - tall, .004 - e)), np.maximum(np.maximum(x - .560, .395 - x + (e - .012) * .9), 1.42 - p[..., 1]) * .8)
    return np.minimum(d, fin)
def bands(p):
    x = np.abs(p[..., 0]); e = sleeve(p); return np.minimum(np.hypot(e - .0165, x - .448), np.hypot(e - .0165, x - .558)) - .0072
def greave(p):
    """A shin plate that rises to a point under the knee."""
    k = np.clip(np.abs(p[..., 0] - .056) / .085, 0, 1)
    return smax(smax(np.abs(FIT["shin"](p) - .0105) - .0052, np.maximum(.165 + .05 * k - p[..., 1], p[..., 1] - .485 + .105 * k) * .9, .005), p[..., 2] - .010, .006)
def clasp(p):
    """A round clasp that holds the cape."""
    d = np.maximum(L((p - V(0, 1.462, -.186)) * V(1, 1, 1.0)) - .034, np.abs(p[..., 2] + .186) - .010)
    d = np.minimum(d, np.maximum(np.abs(np.hypot(p[..., 0], p[..., 1] - 1.462) - .034) - .006, np.abs(p[..., 2] + .186) - .014))
    return d
def wide_belt(p): return belt(np.stack([p[..., 0] * .90, p[..., 1], (p[..., 2] + .012) * .90 - .012], -1))
def buckle(p):
    q = p - V(0, 1.172, -.176); return np.maximum((np.abs(q[..., 0]) + np.abs(q[..., 1])) * .7071 - .030, np.abs(q[..., 2]) - .010)

BONES = [("J_Bip_C_Hips", None, (.001, 1.008, -.010)), ("J_Bip_C_UpperChest", 0, (.001, 1.305, -.002)), ("J_Bip_L_LowerArm", 1, (-.367, 1.394, -.006)), ("J_Bip_R_LowerArm", 1, (.368, 1.394, -.006)),
         ("J_Bip_L_UpperArm", 1, (-.147, 1.405, -.004)), ("J_Bip_L_LowerLeg", 0, (-.062, .577, .001)), ("J_Bip_R_LowerLeg", 0, (.062, .577, .001)), ("J_Bip_L_UpperLeg", 0, (-.084, .964, -.006)), ("J_Bip_R_UpperLeg", 0, (.086, .964, -.006)),
         ("J_Bip_L_Shoulder", 1, (-.024, 1.426, .003)), ("J_Bip_L_Hand", 2, (-.615, 1.394, -.026)), ("J_Bip_R_Hand", 3, (.616, 1.394, -.026)), ("J_Bip_R_UpperArm", 1, (.148, 1.405, -.004))]
def weights(part, v):
    W = np.zeros((len(v), len(BONES)), np.float32); x = v[:, 0]
    if part in ("vambrace", "bands", "shoulder", "shoulder_edge"): return four(BODY.follow(v, BONES))
    if part in ("belt", "buckle"): W[:, 0] = 1
    elif part[:-2] in ("boot", "greave"): W[:, 5 if part[-1] == "l" else 6] = 1
    elif part in ("skirt", "skirt_trim"):
        t = np.clip((.98 - v[:, 1]) / .28, 0, 1) * .62; W[:, 0] = 1 - t; W[:, 7] = t * (x < 0); W[:, 8] = t * (x >= 0)
    else: W[:, 1] = 1
    o = np.argsort(-W, 1)[:, :4]; return o.astype(np.uint8), np.take_along_axis(W, o, 1)

def fine(f, lo, hi, h): return thin(f, mesh(f, lo, hi, h), .30)

def main(src):
    global BODY
    BODY = Body(src); fit(BODY, boot)
    back = ((-.44, .36, -.10), (.44, 1.56, .42)); hips = ((-.33, .66, -.30), (.33, 1.20, .28)); left = ((-.36, 1.37, -.13), (-.06, 1.51, .13))
    arms = [((-.59, 1.26, -.12), (-.36, 1.54, .11)), ((.36, 1.26, -.12), (.59, 1.54, .11))]
    parts = {"cape": fine(cape, *back, .0050), "cape_trim": fine(cape_trim, *back, .0036), "yoke": mesh(yoke, (-.21, 1.41, -.21), (.21, 1.66, .18), .0055),
             "skirt": mesh(skirt, *hips, .0080), "skirt_trim": fine(skirt_trim, *hips, .0036),
             "clasp": mesh(clasp, (-.06, 1.40, -.21), (.06, 1.52, -.16), .0040),
             "belt": mesh(wide_belt, (-.23, 1.06, -.21), (.23, 1.21, .18), .005), "buckle": mesh(buckle, (-.05, 1.12, -.20), (.05, 1.22, -.15), .004)}
    parts = {k: (m[0] - V(0, DROP, 0), *m[1:]) for k, m in parts.items()}
    parts |= {"shoulder": fine(shoulder, *left, .0030), "shoulder_edge": fine(shoulder_edge, *left, .0026), "vambrace": split(vambrace, arms, .0040), "bands": split(bands, arms, .0040)}
    for k, top in (("cape", 1.30), ("cape_trim", 1.30), ("skirt", .95), ("skirt_trim", .95)):   # how far each point hangs, for the wind
        v = parts[k][0]; parts[k] += (np.column_stack([v[:, 0], np.maximum(top - v[:, 1], 0)]).astype(np.float32),)
    b, g = mesh(boot, (-.06, .06, -.08), (.17, .44, .17), .0065), mesh(greave, (-.05, .14, -.13), (.17, .52, .03), .0045)
    parts |= {"boot_r": b, "greave_r": g, "boot_l": mirror(b), "greave_l": mirror(g)}
    write_glb(OUT / "hero_gear.glb", "Gear", parts, BONES, weights)
    j, blob, img = read_vrm(src)
    tint(img["M00_006_01_Tops_01"], (96, 48, 22), (246, 190, 84), 1.05).resize((1024, 1024), Image.LANCZOS).save(OUT / "hero_top.png")
    tint(img["M00_001_01_Bottoms_01"], (26, 24, 40), (120, 114, 150), 1.7).save(OUT / "hero_trousers.png")
    tint(img["M00_001_01_Shoes_01"], (28, 22, 30), (140, 108, 112), 1.6).save(OUT / "hero_boots.png")
    tint(img["M00_000_00_EyeIris_00"], (18, 50, 34), (150, 255, 150), 1.9).save(OUT / "hero_iris.png")
    slim(j, blob, {"M00_006_01_Tops_01", "M00_001_01_Bottoms_01", "M00_001_01_Shoes_01", "M00_000_00_EyeIris_00"}, "hero_body.glb")
if __name__ == "__main__": main(sys.argv[1])

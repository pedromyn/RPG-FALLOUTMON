"""Dresses the CC0 VRoid sample "HairSample_Male" as Rook, the rival trainer.

Sculpts a ragged cape, belt, gauntlet, shoulder plate and boots, and repaints the clothes, hair and eyes.
Usage: python tools/sculpt/rival.py <HairSample_Male.vrm>
"""
from explorer import *
DROP = .139     # his body above the knees sits this much lower than the explorer's

def cape(p):
    x, y, z = p[..., 0], p[..., 1], p[..., 2]; t = np.clip(1.50 - y, 0, 1)
    wide = .150 + t * .17; f = .115 + t * .15 + .016 * (1 + t) * np.sin(x * (34 - t * 10) + 1.) - .9 * x * x * (1 - t * .6)
    d = np.abs(z - f) * .8 - .008
    d = smax(d, np.abs(x) - wide, .008); d = smax(d, y - 1.475, .008)
    hem = .70 + .040 * np.abs(((x * 11 + .3) % 1) - .5) * 2 + .05 * np.sin(x * 9 + 2)
    d = smax(d, hem - y, .006)
    return np.maximum(d, -np.maximum(np.abs(x + .13 + (y - .80) * .1) - .012 * np.clip((.98 - y) * 6, 0, 1.6), y - .98))   # a tear
def cape_trim(p):
    x, y = p[..., 0], p[..., 1]; hem = .70 + .040 * np.abs(((x * 11 + .3) % 1) - .5) * 2 + .05 * np.sin(x * 9 + 2)
    return np.maximum(cape(p) - .003, np.abs(y - hem - .055) - .010)
def cords(p):
    d = np.full(p.shape[:-1], 9., np.float32)
    for s in (-1, 1):
        a = [(s * .125, 1.47, .100), (s * .150, 1.560, .03), (s * .105, 1.530, -.085), (s * .02, 1.415, -.135)]
        for u, v in zip(a, a[1:]): d = np.minimum(d, cap(p, u, v, .011))
    return np.minimum(d, ell(p, (0, 1.41, -.142), (.030, .030, .013)))
def gauntlet(p):
    q = p * V(-1, 1, 1); a = np.hypot(q[..., 1] - 1.534, q[..., 2] + .012); x = q[..., 0]
    d = smax(np.abs(a - .056 + (x - .42) * .04) - .008, np.abs(x - .485) - .095, .008)
    for c in (.40, .485, .57): d = np.minimum(d, np.hypot(a - .060 + (x - .42) * .04, x - c) - .011)
    return d
def plate(p):
    q = p - V(.158, 1.552, -.008); d = np.full(p.shape[:-1], 9., np.float32)
    for x, y, r in ((0, .012, .088), (.038, -.010, .082)):
        o = q - V(x, y, 0); k = np.abs(L(o * V(1, 1.05, .92)) - r) - .0065
        d = np.minimum(d, smax(smax(k, -(o[..., 1] - .004), .006), np.abs(o[..., 0] - .012) - .046, .006))
    for a in (-.5, 0., .5): d = np.minimum(d, cap(p, (.165, 1.635, -.008 + a * .10), (.175, 1.695 - abs(a) * .03, -.008 + a * .15), .012, .003))
    return d
def wide_belt(p): return belt(np.stack([p[..., 0] * .90, p[..., 1], (p[..., 2] + .012) * .90 - .012], -1))
def buckle(p): return np.maximum(box(p, (0, 1.172, -.176), (.034, .030, .010), .005), -box(p, (0, 1.172, -.176), (.020, .017, .03), .004))

BONES = [("J_Bip_C_Hips", None, (.001, 1.008, -.010)), ("J_Bip_C_UpperChest", 0, (.001, 1.305, -.002)), ("J_Bip_L_LowerArm", 1, (-.367, 1.394, -.006)), ("J_Bip_R_UpperArm", 1, (.149, 1.405, -.004)),
         ("J_Bip_L_LowerLeg", 0, (-.062, .577, .001)), ("J_Bip_R_LowerLeg", 0, (.062, .577, .001))]
def weights(part, v):
    W = np.zeros((len(v), 6), np.float32)
    if part in ("belt", "buckle", "pouches"): W[:, 0] = 1
    elif part == "gauntlet": W[:, 2] = 1
    elif part == "plate": W[:, 1] = .5; W[:, 3] = .5
    elif part[:-2] in ("boot", "guard"): W[:, 4 if part[-1] == "l" else 5] = 1
    else: W[:, 1] = 1
    o = np.argsort(-W, 1)[:, :4]; return o.astype(np.uint8), np.take_along_axis(W, o, 1)

def main(src):
    parts = {"cape": mesh(cape, (-.36, .62, -.02), (.36, 1.50, .32), .0075), "cape_trim": mesh(cape_trim, (-.36, .62, -.02), (.36, 1.0, .32), .0065), "cords": mesh(cords, (-.19, 1.36, -.18), (.19, 1.59, .14), .005),
             "gauntlet": mesh(gauntlet, (-.62, 1.44, -.10), (-.37, 1.63, .08), .005), "plate": mesh(plate, (.06, 1.50, -.13), (.32, 1.72, .11), .005),
             "belt": mesh(wide_belt, (-.23, 1.06, -.21), (.23, 1.21, .18), .005), "buckle": mesh(buckle, (-.05, 1.12, -.20), (.05, 1.22, -.15), .004), "pouches": mesh(lambda p: pouches(p * V(.92, 1, 1)), (-.25, 1.04, -.12), (.26, 1.19, .12), .0055)}
    parts = {k: (m[0] - V(0, DROP, 0), *m[1:]) for k, m in parts.items()}
    for k in ("cape", "cape_trim"): v = parts[k][0]; parts[k] += (np.column_stack([v[:, 0], np.maximum(1.30 - v[:, 1], 0)]).astype(np.float32),)
    b, g = mesh(boot, (-.06, .06, -.08), (.17, .44, .17), .0065), mesh(guard, (-.06, .16, -.08), (.17, .41, .03), .006)
    parts |= {"boot_r": b, "guard_r": g, "boot_l": mirror(b), "guard_l": mirror(g)}
    write_glb(OUT / "rival_gear.glb", "Gear", parts, BONES, weights)
    j, blob, img = read_vrm(src)
    tint(img["M00_006_01_Tops_01"], (96, 48, 22), (246, 190, 84), 1.05).resize((1024, 1024), Image.LANCZOS).save(OUT / "rival_top.png")
    tint(img["M00_001_01_Bottoms_01"], (34, 32, 46), (150, 146, 176), 1.8).save(OUT / "rival_trousers.png")
    tint(img["M00_001_01_Shoes_01"], (34, 26, 30), (170, 130, 120), 1.6).save(OUT / "rival_boots.png")
    tint(img["M00_000_00_EyeIris_00"], (18, 50, 34), (150, 255, 150), 1.9).save(OUT / "rival_iris.png")
    slim(j, blob, {"M00_006_01_Tops_01", "M00_001_01_Bottoms_01", "M00_001_01_Shoes_01", "M00_000_00_EyeIris_00"}, "rival_body.glb")
if __name__ == "__main__": main(sys.argv[1])

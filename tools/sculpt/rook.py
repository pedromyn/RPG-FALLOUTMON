"""Dresses the CC0 VRoid sample "Sakurada Fumiriya" as Rook, the battle-worn rival.

Sculpts the torn scarf and coat, bandages, mismatched armour and boots, and repaints the clothes, hair, eyes and face.
Usage: python tools/sculpt/rook.py <Sakurada_Fumiriya.vrm>
"""
from people import *

def scarf(p):
    d = np.full(p.shape[:-1], 9., np.float32)
    for y0, rx, rz, r, t in ((1.588, .112, .092, .034, .28), (1.622, .098, .080, .031, .10), (1.572, .098, .098, .030, .55)):
        e, th = ering(p, y0, rx, rz)
        y = p[..., 1] - y0 - t * (p[..., 2] + .012) - .008 * np.sin(th * 2 + y0 * 90)
        d = smin(d, np.hypot(e, y * .85) - r - .004 * np.sin(th * 7 + y * 60), .010)
    return smin(d, ell(p, (-.055, 1.565, -.112), (.034, .036, .028)), .012)
def strip(p, pts, w, t):
    d = np.full(p.shape[:-1], 9., np.float32)
    for a, b in zip(pts, pts[1:]):
        a, b = V(*a), V(*b); ab = b - a; f = np.clip(((p - a) @ ab) / (ab @ ab), 0, 1); q = p - a - f[..., None] * ab
        wide = w + .035 * np.clip(1.5 - p[..., 1], 0, 1)
        d = smin(d, np.maximum(np.abs(q[..., 0]) - wide, np.hypot(q[..., 1], q[..., 2]) - t), .01)
    return d
def rag(x, k):
    """A torn edge: big uneven teeth with small ones on top. About 0 to 1."""
    saw = lambda u: np.abs(u % 1 - .5) * 2
    return .60 * saw(x * k + .31 * np.sin(x * k * .9)) + .28 * saw(x * k * 2.7 + .2) + .12 * saw(x * k * 6.1)
def scarf_tails(p):
    x, y = p[..., 0], p[..., 1]; r = .007 * np.sin(x * 120); q = p + np.stack([0 * r, 0 * r, r], -1)
    a = strip(q, [(-.05, 1.60, .075), (-.080, 1.40, .130), (-.100, 1.15, .190), (-.125, .86, .245)], .046, .010)
    b = strip(q, [(.03, 1.60, .080), (.045, 1.42, .120), (.060, 1.24, .150)], .044, .010)
    a = smax(a, (.90 + .15 * rag(x, 17) - y) * .6, .004); b = smax(b, (1.24 + .13 * rag(x + .1, 19) - y) * .6, .004)
    for hx, hy, rx, ry in ((-.110, 1.09, .017, .034), (-.078, 1.27, .010, .020), (.052, 1.40, .012, .020)):       # holes
        a = np.maximum(a, -(np.hypot((x - hx) / rx, (y - hy) / ry) - 1) * rx); b = np.maximum(b, -(np.hypot((x - hx) / rx, (y - hy) / ry) - 1) * rx)
    return np.minimum(a, b)
def coat_shape(p):
    t = np.clip(1.20 - p[..., 1], 0, 1); th = np.arctan2(p[..., 0], -(p[..., 2] + .012))
    fold = 1 + .10 * np.clip(t * 1.6, 0, 1) * np.sin(th * 8 + 1); e, _ = ering(p, 0, (.158 + t * .20) * fold, (.132 + t * .22) * fold)
    return e, t, th
def torn_hem(th): return .60 + .12 * np.clip(th * .8, -.6, 1) + .13 * rag(th, 2.3)      # one side is much shorter
def coat(p):
    e, t, th = coat_shape(p); d = np.abs(e) - .0075
    d = smax(d, (torn_hem(th) - p[..., 1]) * .75, .005); d = smax(d, p[..., 1] - 1.185, .008)
    d = smax(d, (.34 + t * .60 - np.abs(th)) * .16, .008)
    for at, top, w in ((np.pi, 1.06, .16), (1.75, .92, .10), (-2.15, .86, .12)):                                    # rips that open downwards
        g = np.abs((th - at + np.pi) % (2 * np.pi) - np.pi); d = smax(d, (w * np.clip((top - p[..., 1]) * 3, 0, 1) - g) * .2, .004)
    return d
def patch(p):
    """A square of other cloth sewn on the long side."""
    e, _, th = coat_shape(p); u, v = (th + 1.35) * .24, p[..., 1] - .955; c, s = .97, .24
    return np.maximum(np.abs(e) - .0120, np.maximum(np.abs(u * c + v * s) - .046, np.abs(v * c - u * s) - .052))
def stitches(p):
    e, _, th = coat_shape(p); u, v = (th + 1.35) * .24, p[..., 1] - .955; c, s = .97, .24; a, b = u * c + v * s, v * c - u * s
    ring = np.abs(np.maximum(np.abs(a) - .046, np.abs(b) - .052)); run = np.where(np.abs(a) / .046 > np.abs(b) / .052, b, a)
    return np.maximum(np.abs(e) - .0150, np.maximum(np.abs(run / .021 % 1 - .5) * .021 - .0035, ring - .0095))
def bandage(p):
    """Cloth wound round both forearms and the bare upper arm, with a loose end."""
    s = sx(p); x = s[..., 0]; y, z = s[..., 1] - 1.534, s[..., 2] + .012; a, th = np.hypot(y, z), np.arctan2(y, z)
    turn = np.abs(((x + th * .0045 + .004 * np.sin(x * 90)) / .029) % 1 - .5) * 2
    d = smax(a - .0455 + (x - .42) * .050 - .0050 * np.sqrt(1 - turn ** 2 * .95), np.abs(x - .500) - .098, .005)
    up = smax(a - .0500 - .0050 * np.sqrt(1 - turn ** 2 * .95), np.abs(x - .312) - .034, .005)
    d = np.minimum(d, np.where(p[..., 0] > 0, up, 9.)); d = np.maximum(d, -(a - .028))
    return np.minimum(d, np.minimum(strip(p, [(.415, 1.500, .030), (.395, 1.440, .050), (.410, 1.375, .048)], .011, .0045), strip(p, [(-.585, 1.500, .020), (-.575, 1.445, .040), (-.590, 1.40, .036)], .010, .0045)))
def plate(p):
    """One big dented shoulder plate cut from a sign, on his left."""
    q = (p - V(-.178, 1.548, -.008)); dent = .012 * np.exp(-((q[..., 0] + .055) ** 2 + (q[..., 2] + .05) ** 2) / .0011)
    d = np.abs(L(q * V(1, 1.02, .88)) - .108 + dent) - .0070
    d = smax(d, -(q[..., 1] - .010 + .16 * np.abs(q[..., 2])), .005); d = smax(d, np.abs(q[..., 0] + .010) - .088, .005)
    return np.maximum(d, -(np.abs(q[..., 0] + .098 - q[..., 2] * .5) * .8 - .012 * np.clip((.055 - q[..., 1]) * 60, 0, 1)))   # a crack at the edge
def plate_paint(p):
    q = p - V(-.178, 1.548, -.008); st = np.abs(((q[..., 0] + q[..., 2] * .9) / .062) % 1 - .5) * .062 - .0155 + .004 * np.sin(q[..., 2] * 190) * np.sin(q[..., 0] * 230)
    return np.maximum(plate(p) - .0025, np.maximum(st, .035 - q[..., 1]))
def rivets(p):
    d = np.full(p.shape[:-1], 9., np.float32)
    for x, z in ((-.105, -.060), (-.105, .045), (-.245, -.045), (-.245, .030)):
        q = V(x + .178, 0, z + .008); y = 1.548 + np.sqrt(max(.108 ** 2 - q[0] ** 2 - (q[2] * .88) ** 2, 0)) / 1.02; d = np.minimum(d, L(p - V(x, y, z)) - .0105)
    return np.minimum(d, np.maximum(box(p, (0, 1.172, -.158), (.034, .030, .010), .005), -box(p, (0, 1.172, -.158), (.020, .017, .03), .004)))
def strap(p):
    """The strap that carries the plate, across the chest."""
    a, b = V(-.130, 1.560, 0), V(.150, 1.215, 0); n = V(.776, .630, 0); off = (p - a) @ n; e, _ = ering(p, 0, .172, .140)
    return smax(smax(np.abs(e) - .0065, np.abs(off) - .017, .004), np.abs(p[..., 1] - 1.365) - .200, .006)
def teeth(p):
    """A cord with three monster teeth."""
    e, th = ering(p, 0, .120, .128); y = 1.482 - .062 * np.cos(th); d = np.where(np.abs(th) < 1.6, np.hypot(e, p[..., 1] - y) - .0050, 9.)
    for a in (-.42, 0., .42):
        c = V(np.sin(a) * .126, 1.482 - .062 * np.cos(a) - .004, -.012 - np.cos(a) * .134); d = np.minimum(d, cap(p, c, c + V(np.sin(a) * .004, -.040 - .012 * np.cos(a * 2.4), -.006), .0095, .0015))
    return d
def wraps(p):
    """One shin has a steel guard; the other only has strips of leather."""
    e, y = shaft(p), p[..., 1]; turn = np.abs(((y + .012 * np.sin(np.arctan2(p[..., 0] - .052, p[..., 2] - .045))) / .042) % 1 - .5) * 2
    return smax(np.abs(e - calf(y) - .012) - .0035 - .0050 * np.sqrt(1 - turn ** 2 * .95), np.abs(y - .275) - .105, .006)

BONES = [("J_Bip_C_Hips", None, (.001, 1.147, -.013)), ("J_Bip_L_UpperLeg", 0, (-.084, 1.103, -.009)), ("J_Bip_R_UpperLeg", 0, (.086, 1.103, -.009)),
         ("J_Bip_C_UpperChest", 0, (.001, 1.444, -.005)), ("J_Bip_C_Neck", 3, (.001, 1.595, .006)), ("J_Bip_L_UpperArm", 3, (-.147, 1.543, -.007)), ("J_Bip_R_UpperArm", 3, (.149, 1.543, -.007)),
         ("J_Bip_L_LowerArm", 5, (-.367, 1.533, -.008)), ("J_Bip_R_LowerArm", 6, (.368, 1.533, -.008)),
         ("J_Bip_L_LowerLeg", 1, (-.055, .577, .008)), ("J_Bip_R_LowerLeg", 2, (.056, .577, .008))]
def weights(part, v):
    W = np.zeros((len(v), len(BONES)), np.float32); x, y, z = v.T
    if part == "scarf": W[:, 3] = .75; W[:, 4] = .25
    elif part in ("coat", "patch", "stitches"):
        t = np.clip((1.12 - y) / .30, 0, 1) * .55; r = np.clip(.5 + x / .12, 0, 1); W[:, 0] = 1 - t; W[:, 1] = t * (1 - r); W[:, 2] = t * r
    elif part in ("belt", "pouches"): W[:, 0] = 1
    elif part in ("boot_l", "guard"): W[:, 9] = 1
    elif part in ("boot_r", "wraps"): W[:, 10] = 1
    elif part == "bandage": W[:, 7] = x < 0; W[:, 8] = x > .36; W[:, 6] = (x > 0) & (x <= .36)
    elif part in ("plate", "plate_paint", "rivets"): W[:, 0] = y < 1.3; W[:, 3] = .5 * (y >= 1.3); W[:, 5] = .5 * (y >= 1.3)
    elif part == "strap": W[:, 0] = np.clip((1.44 - y) / .24, 0, 1); W[:, 3] = 1 - W[:, 0]
    else: W[:, 3] = 1
    o = np.argsort(-W, 1)[:, :4]; w = np.take_along_axis(W, o, 1); return o.astype(np.uint8), (w / w.sum(1, keepdims=True)).astype(np.float32)

def scar(j, blob, img):
    """Paints a scar across the bridge of the nose and the left cheek, finding the place on the picture from the face's own shape."""
    pic = img["M00_000_Face_00"].convert("RGBA"); W, H = pic.size; n = 1024
    yy, xx = np.mgrid[0:n, 0:n]; uv = np.stack([(xx + .5) / n, (yy + .5) / n], -1).astype(np.float32); at = np.full((n, n, 3), 9., np.float32)
    for m in j["meshes"]:
        for q in m["primitives"]:
            if j["materials"][q["material"]]["name"] != "M00_000_00_Face_00_SKIN": continue
            v, t = accessor(j, blob, q["attributes"]["POSITION"]), accessor(j, blob, q["attributes"]["TEXCOORD_0"])
            for a, b, c in accessor(j, blob, q["indices"]).reshape(-1, 3).astype(int):
                if min(v[a, 2], v[b, 2], v[c, 2]) > -.06: continue
                T = t[[a, b, c]]; lo, hi = np.floor(T.min(0) * n).astype(int), np.ceil(T.max(0) * n).astype(int) + 1
                lo, hi = np.clip(lo, 0, n), np.clip(hi, 0, n); s = uv[lo[1]:hi[1], lo[0]:hi[0]]; e1, e2 = T[1] - T[0], T[2] - T[0]; k = e1[0] * e2[1] - e1[1] * e2[0]
                if abs(k) < 1e-12 or 0 in s.shape: continue
                w = s - T[0]; B = (w[..., 0] * e2[1] - w[..., 1] * e2[0]) / k; C = (e1[0] * w[..., 1] - e1[1] * w[..., 0]) / k; ok = (B >= -.01) & (C >= -.01) & (B + C <= 1.01)
                at[lo[1]:hi[1], lo[0]:hi[0]][ok] = (v[a] + B[..., None] * (v[b] - v[a]) + C[..., None] * (v[c] - v[a]))[ok]
    a, b = V(.018, 1.727), V(-.052, 1.700); q = at[..., :2]; f = np.clip(((q - a) @ (b - a)) / ((b - a) @ (b - a)), 0, 1); d = L(q - a - f[..., None] * (b - a))
    wide = .0030 * np.sin(np.pi * np.clip(f * .92 + .04, 0, 1)) ** .6 + .0004
    for g in (.30, .62): c = a + (b - a) * g; d = np.minimum(d, np.abs((q - c) @ V(.93, .36)) + 9 * (np.abs((q - c) @ V(-.36, .93)) > .0065))   # two stitches
    ink = np.asarray(Image.fromarray((np.clip((wide - np.where(at[..., 0] > 8, 9, d)) / .0007 + .5, 0, 1) * 255).astype(np.uint8)).resize((W, H), Image.LANCZOS)).astype(np.float32)[..., None] / 255
    px = np.asarray(pic).astype(np.float32); px[..., :3] = px[..., :3] * (1 - ink) + V(196, 92, 84) * ink
    out = io.BytesIO(); Image.fromarray(px.astype(np.uint8)).convert("RGB").save(out, "PNG"); print("scar covers", int((ink > .5).sum()), "pixels"); return out.getvalue()

def main(src):
    hips = ((-.36, .50, -.36), (.36, 1.22, .34)); left = ((-.32, 1.52, -.15), (-.07, 1.70, .13))
    parts = {"scarf": mesh(scarf, (-.18, 1.47, -.18), (.18, 1.69, .15), .006), "tails": mesh(scarf_tails, (-.20, .84, .04), (.13, 1.64, .29), .0055),
             "coat": mesh(coat, *hips, .0080), "patch": mesh(patch, *hips, .0065), "stitches": mesh(stitches, *hips, .0050),
             "belt": mesh(belt, (-.2, 1.06, -.18), (.2, 1.21, .16), .005), "pouches": mesh(pouches, (-.23, 1.04, -.12), (.24, 1.19, .12), .0055), "strap": mesh(strap, (-.19, 1.14, -.17), (.19, 1.57, .15), .005),
             "bandage": split(bandage, [((-.62, 1.36, -.08), (-.38, 1.60, .08)), ((.26, 1.34, -.08), (.62, 1.60, .08))], .0045), "teeth": mesh(teeth, (-.15, 1.35, -.18), (.15, 1.53, .03), .004),
             "plate": mesh(plate, *left, .0045), "plate_paint": mesh(plate_paint, *left, .0040), "rivets": split(rivets, [left, ((-.05, 1.13, -.18), (.05, 1.21, -.13))], .0040)}
    b = mesh(boot, (-.06, .06, -.08), (.17, .44, .17), .0065)
    parts |= {"boot_r": b, "boot_l": mirror(b), "guard": mirror(mesh(guard, (-.06, .16, -.08), (.17, .41, .03), .006)), "wraps": mesh(wraps, (-.06, .15, -.08), (.17, .40, .17), .0055)}
    for k, top in (("tails", 1.52), ("coat", 1.0), ("patch", 1.0), ("stitches", 1.0)):   # how far each point hangs, for the wind
        v = parts[k][0]; parts[k] += (np.column_stack([v[:, 0], np.maximum(top - v[:, 1], 0)]).astype(np.float32),)
    write_glb(OUT / "rook_gear.glb", "Gear", parts, BONES, weights)
    j, blob, img = read_vrm(src); face = scar(j, blob, img)
    top = img["M00_001_Tops_01"].convert("RGBA"); a = np.asarray(top).astype(np.float32); s = a[..., :3]
    knit = ((s.max(-1) < 92) & (np.arange(a.shape[0])[:, None] > a.shape[0] * .34))[..., None]
    vest = np.asarray(tint(top, (30, 26, 32), (150, 128, 122), 1.5)).astype(np.float32)[..., :3]; shirt = np.asarray(tint(top, (74, 62, 62), (206, 192, 170))).astype(np.float32)[..., :3]
    a[..., :3] = np.where(knit, vest, shirt); Image.fromarray(a.astype(np.uint8)).resize((1024, 1024), Image.LANCZOS).save(OUT / "rook_top.png")
    tint(img["M00_001_Bottoms_01"], (40, 34, 36), (190, 170, 146), 1.6).save(OUT / "rook_trousers.png")
    tint(img["M00_001_Shoes_01"], (40, 26, 22), (210, 140, 96), 1.6).save(OUT / "rook_boots.png")
    tint(img["M00_000_EyeIris_00"], (64, 18, 14), (255, 214, 72), 1.9).save(OUT / "rook_iris.png")
    slim(j, blob, {"M00_001_Tops_01", "M00_001_Bottoms_01", "M00_001_Shoes_01", "M00_000_EyeIris_00"}, "rook_body.glb", {"M00_000_Face_00": face})
if __name__ == "__main__": main(sys.argv[1])

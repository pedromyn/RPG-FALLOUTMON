"""Dresses the CC0 VRoid sample "Sakurada Fumiriya" as Falloutmon's explorer.

Sculpts the scarf, coat, belt, bracers, boots, shoulder plate and scrap blade, and
repaints the clothes, hair and eyes. The face and body stay the sample's.
Usage: python tools/sculpt/explorer.py <Sakurada_Fumiriya.vrm>
"""
import io, json, pathlib, struct, sys
import numpy as np
from PIL import Image
from sculpt import *

OUT = pathlib.Path(__file__).resolve().parents[2] / "godot/showcase"
# The sample stands in a T-pose at the origin and faces -Z. Its left is -X.
def ering(p, y0, rx, rz, cz=-.012):
    """Distance outside an ellipse in the ground plane."""
    q = np.stack([p[..., 0] / rx, (p[..., 2] - cz) / rz], -1); k = L(q)
    return (k - 1) * np.minimum(rx, rz), np.arctan2(p[..., 0], -(p[..., 2] - cz))
def box(p, c, h, r=.008):
    q = np.abs(p - V(*c)) - V(*h) + r
    return np.minimum(q.max(-1), 0) + L(np.maximum(q, 0)) - r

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
def scarf_tails(p):
    r = .006 * np.sin(p[..., 0] * 130)
    q = p + np.stack([0 * r, 0 * r, r], -1)
    a = strip(q, [(-.05, 1.60, .075), (-.075, 1.42, .125), (-.085, 1.20, .175), (-.10, .98, .215)], .046, .010)
    b = strip(q, [(.03, 1.60, .080), (.035, 1.40, .120), (.045, 1.15, .160)], .040, .010)
    notch = lambda x, y: (np.abs(p[..., 0] - x) * 1.1 - (y - p[..., 1])) * .6
    return np.minimum(smax(a, -notch(-.10, 1.03), .004), smax(b, -notch(.045, 1.20), .004))
def coat(p):
    t = np.clip(1.20 - p[..., 1], 0, 1); th = np.arctan2(p[..., 0], -(p[..., 2] + .012))
    fold = 1 + .10 * np.clip(t * 1.6, 0, 1) * np.sin(th * 8 + 1)
    e, _ = ering(p, 0, (.158 + t * .20) * fold, (.132 + t * .22) * fold)
    d = np.abs(e) - .0075
    hem = .60 + .05 * np.cos(th * 2) + .012 * np.sin(th * 13)
    d = smax(d, hem - p[..., 1], .008); d = smax(d, p[..., 1] - 1.185, .008)
    d = smax(d, (.30 + t * .55 - np.abs(th)) * .16, .010)
    return smax(d, (.10 * np.clip(t * 2 - .3, 0, 1) - (np.pi - np.abs(th))) * .2, .010)
def coat_trim(p):
    t = np.clip(1.20 - p[..., 1], 0, 1); th = np.arctan2(p[..., 0], -(p[..., 2] + .012))
    hem = .60 + .05 * np.cos(th * 2) + .012 * np.sin(th * 13)
    near = np.minimum(np.abs(p[..., 1] - hem - .030) - .008, np.abs(np.abs(th) - .30 - t * .55 - .085) * .2 - .0055)
    return np.maximum(coat(p) - .003, near)
def belt(p):
    e, th = ering(p, 0, .166, .140)
    d = smax(np.abs(e) - .010, np.abs(p[..., 1] - 1.172) - .024, .006)
    e2, th2 = ering(p, 0, .172, .148); y = p[..., 1] - 1.13 - .035 * np.sin(th2 + .4)
    return np.minimum(d, smax(np.abs(e2) - .008, np.abs(y) - .013, .005))
def pouches(p):
    d = np.full(p.shape[:-1], 9., np.float32)
    for x, z, s in ((-.178, -.055, 1.), (-.185, .040, 1.1), (.186, .05, 1.)):
        d = np.minimum(d, smin(box(p, (x, 1.115, z), (.026, .045 * s, .036), .014), box(p, (x * 1.03, 1.145, z), (.028, .018, .040), .010), .004))
    return d
def metal(p):
    d = np.maximum(box(p, (0, 1.172, -.158), (.034, .030, .010), .005), -box(p, (0, 1.172, -.158), (.020, .017, .03), .004))
    # layered shoulder plates on the character's left
    q = p - V(-.155, 1.545, -.008)
    for i, (x, y, r) in enumerate(((0, .012, .078), (-.032, -.004, .074), (-.062, -.024, .068))):
        o = q - V(x, y, 0); s = np.abs(L(o * V(1, 1.05, .92)) - r) - .0055
        d = np.minimum(d, smax(smax(s, -(o[..., 1] - .006), .006), np.abs(o[..., 0] + .012) - .036, .006))
    for y in (1.548,): d = np.minimum(d, L(p - V(-.150, 1.638, -.010)) - .011)
    # plate on the sword arm and shin guards
    a = np.hypot((p[..., 1] - 1.534), p[..., 2] + .012)
    pl = smax(np.abs(a - .053) - .0055, np.abs(p[..., 0] - .505) - .062, .006); d = np.minimum(d, smax(pl, 1.552 - p[..., 1], .006))
    return d
def leather(p):
    s = sx(p); a = np.hypot(s[..., 1] - 1.534, s[..., 2] + .012); x = s[..., 0]
    r = .046 - (x - .42) * .05
    d = smax(a - r, np.abs(x - .502) - .080, .006)
    for c in (.435, .57): d = np.minimum(d, np.hypot(a - r, x - c) - .0085)
    d = smax(d, -(a - .030), .003)
    return d
# Boots are sculpted for one leg and mirrored, because the legs almost touch in the T-pose.
shaft = lambda p: np.hypot(p[..., 0] - .052, (p[..., 2] - .045) * .80)
def boot(p):
    e, y = shaft(p), p[..., 1]
    b = smax(np.abs(e - .068 - .02 * np.clip((y - .3) / .12, 0, 1)) - .008, np.abs(y - .25) - .165, .008)
    for c in (.17, .37): b = np.minimum(b, np.hypot(e - .078 - .01 * (c > .3), y - c) - .010)
    return b
def guard(p):
    return smax(smax(np.abs(shaft(p) - .081) - .0055, np.abs(p[..., 1] - .285) - .10, .008), p[..., 2] - .012, .008)
def mirror(m):
    v, n, t = m; f = V(-1, 1, 1); return v * f, n * f, t[:, ::-1]
BX = .690
def blade(p):
    x, y, z = p[..., 0] - BX, p[..., 1] - 1.512, p[..., 2]
    w = np.maximum(np.maximum(-.030 - x, x - .070), np.maximum(z + .150, -.93 - z + (.07 - x) * -.9))
    w = np.maximum(w, -(np.hypot(x + .005, z + .80) - .016)); w = np.maximum(w, -(np.hypot(x + .030, z + .45) - .022))
    thick = .0075 * np.clip((.070 - x) / .035, .12, 1)
    return np.maximum(w, np.abs(y) - thick)
def paint(p):
    x, z = p[..., 0] - BX, p[..., 2]; st = np.abs(((z + x * .9) / .11) % 1 - .5) * .11 - .0275
    chip = .0035 * np.sin(z * 171) * np.sin(x * 260 + z * 60)
    return np.maximum(np.maximum(np.abs(p[..., 1] - 1.512) - .0095, np.maximum(st + chip, np.maximum(x - .026 + chip, -.027 - x))), np.maximum(z + .19, -.80 - z))
def grip(p):
    d = cap(p, (BX, 1.512, .11), (BX, 1.512, -.13), .0155) - .002 * np.sin(p[..., 2] * 260 + p[..., 0] * 90)
    d = np.minimum(d, L(p - V(BX, 1.512, .118)) - .024)
    return np.minimum(d, box(p, (BX + .015, 1.512, -.145), (.062, .016, .012), .006))

BONES = [("J_Bip_C_Hips", None, (.001, 1.147, -.013)), ("J_Bip_L_UpperLeg", 0, (-.084, 1.103, -.009)), ("J_Bip_R_UpperLeg", 0, (.086, 1.103, -.009)),
         ("J_Bip_C_UpperChest", 0, (.001, 1.444, -.005)), ("J_Bip_C_Neck", 3, (.001, 1.595, .006)), ("J_Bip_L_UpperArm", 3, (-.147, 1.543, -.007)),
         ("J_Bip_L_LowerArm", 5, (-.367, 1.533, -.008)), ("J_Bip_R_LowerArm", 3, (.368, 1.533, -.008)), ("J_Bip_R_Hand", 7, (.616, 1.533, -.029)),
         ("J_Bip_L_LowerLeg", 1, (-.055, .577, .008)), ("J_Bip_R_LowerLeg", 2, (.056, .577, .008))]
def weights(part, v):
    W = np.zeros((len(v), len(BONES)), np.float32); x, y, z = v.T
    if part in ("scarf",): W[:, 3] = .75; W[:, 4] = .25
    elif part == "tails": W[:, 3] = 1
    elif part in ("coat", "trim"):
        t = np.clip((1.12 - y) / .30, 0, 1) * .55; r = np.clip(.5 + x / .12, 0, 1); W[:, 0] = 1 - t; W[:, 1] = t * (1 - r); W[:, 2] = t * r
    elif part in ("belt", "pouches"): W[:, 0] = 1
    elif part[:-2] in ("boot", "guard"): W[:, 9 if part[-1] == "l" else 10] = 1
    elif part in ("blade", "paint", "grip"): W[:, 8] = 1
    else:
        W[:, 6] = (x < -.3); W[:, 7] = x > .3; W[:, 5] = (x > -.3) & (x < -.05) & (y > 1.3)
        W[:, 0] = W.sum(1) == 0
        sh = W[:, 5] * .5; W[:, 5] -= sh; W[:, 3] += sh
    o = np.argsort(-W, 1)[:, :4]; w = np.take_along_axis(W, o, 1)
    return o.astype(np.uint8), (w / w.sum(1, keepdims=True)).astype(np.float32)

def split(f, boxes, h):
    vs, ns, ts, n = [], [], [], 0
    for lo, hi in boxes:
        v, m, t = mesh(f, lo, hi, h); vs.append(v); ns.append(m); ts.append(t + n); n += len(v)
    return np.concatenate(vs), np.concatenate(ns), np.concatenate(ts)

def tint(img, dark, light, gain=1.):
    """Repaints an image between two colours by its brightness, keeping alpha and the painted folds."""
    a = np.asarray(img.convert("RGBA")).astype(np.float32); y = np.clip((a[..., :3] @ V(.3, .59, .11)) / 255 * gain, 0, 1)[..., None]
    a[..., :3] = V(*dark) * (1 - y) + V(*light) * y; return Image.fromarray(a.astype(np.uint8))

def slim(j, blob, repainted, out_name="explorer_body.glb"):
    """Writes the body without the VRM extras, normal maps and pictures the game replaces."""
    keep, images, textures = {}, [], []
    for m in j["materials"]:
        t = m["pbrMetallicRoughness"].get("baseColorTexture"); tex = None
        if t is not None:
            im = j["images"][j["textures"][t["index"]]["source"]]
            if im["name"] not in repainted:
                if im["name"] not in keep: keep[im["name"]] = len(images); images.append(im); textures.append({"source": len(images) - 1})
                tex = {"index": keep[im["name"]]}
        pbr = {"baseColorFactor": m["pbrMetallicRoughness"].get("baseColorFactor", [1, 1, 1, 1])} | ({"baseColorTexture": tex} if tex else {})
        name = m["name"]; m.clear(); m.update(name=name, pbrMetallicRoughness=pbr)
    views, out, moved = [], bytearray(), {}
    def move(i):
        if i not in moved:
            b = dict(j["bufferViews"][i]); o = b.get("byteOffset", 0); out.extend(b"\0" * (-len(out) % 4)); d = blob[o:o + b["byteLength"]]
            b["byteOffset"] = len(out); out.extend(d); moved[i] = len(views); views.append(b)
        return moved[i]
    for a in j["accessors"]:
        if "bufferView" in a: a["bufferView"] = move(a["bufferView"])
        for part in a.get("sparse", {}).values():
            if isinstance(part, dict): part["bufferView"] = move(part["bufferView"])
    for i in images: i["bufferView"] = move(i["bufferView"])
    for k in ("extensions", "extensionsUsed", "samplers"): j.pop(k, None)
    out.extend(b"\0" * (-len(out) % 4)); j.update(images=images, textures=textures, bufferViews=views, buffers=[{"byteLength": len(out)}])
    js = json.dumps(j).encode(); js += b" " * (-len(js) % 4)
    (OUT / out_name).write_bytes(struct.pack("<III", 0x46546C67, 2, 28 + len(js) + len(out)) + struct.pack("<II", len(js), 0x4E4F534A) + js + struct.pack("<II", len(out), 0x004E4942) + out)

def read_vrm(src):
    """Returns the glTF description, its data and its pictures by name."""
    data = pathlib.Path(src).read_bytes(); n = struct.unpack("<I", data[12:16])[0]; j = json.loads(data[20:20 + n]); blob = data[28 + n:]
    img = {}
    for i in j["images"]:
        b = j["bufferViews"][i["bufferView"]]; o = b.get("byteOffset", 0); img[i["name"]] = Image.open(io.BytesIO(blob[o:o + b["byteLength"]]))
    return j, blob, img

def main(src):
    parts = {"scarf": mesh(scarf, (-.18, 1.47, -.18), (.18, 1.69, .15), .006),
             "tails": mesh(scarf_tails, (-.17, .94, .04), (.10, 1.64, .26), .006),
             "coat": mesh(coat, (-.36, .50, -.36), (.36, 1.22, .34), .0085), "trim": mesh(coat_trim, (-.36, .50, -.36), (.36, 1.22, .34), .007),
             "belt": mesh(belt, (-.2, 1.06, -.18), (.2, 1.21, .16), .005), "pouches": mesh(pouches, (-.23, 1.04, -.12), (.24, 1.19, .12), .0055),
             "metal": split(metal, [((-.29, 1.50, -.12), (-.05, 1.67, .10)), ((-.05, 1.13, -.18), (.05, 1.21, -.13)), ((.42, 1.53, -.08), (.59, 1.61, .06))], .0045),
             "leather": split(leather, [((-.60, 1.46, -.08), (-.40, 1.60, .05)), ((.40, 1.46, -.08), (.60, 1.60, .05))], .005),
             "blade": mesh(blade, (.64, 1.49, -1.03), (.78, 1.535, -.12), .004), "paint": mesh(paint, (.65, 1.49, -.84), (.73, 1.535, -.17), .004), "grip": mesh(grip, (.62, 1.48, -.17), (.78, 1.55, .15), .0045)}
    b, g = mesh(boot, (-.06, .06, -.08), (.17, .44, .17), .0065), mesh(guard, (-.06, .16, -.08), (.17, .41, .03), .006)
    parts |= {"boot_r": b, "guard_r": g, "boot_l": mirror(b), "guard_l": mirror(g)}
    for k, top in (("tails", 1.52), ("coat", 1.0), ("trim", 1.0)):   # how far each point hangs, for the wind
        v = parts[k][0]; parts[k] += (np.column_stack([v[:, 0], np.maximum(top - v[:, 1], 0)]).astype(np.float32),)
    write_glb(OUT / "explorer_gear.glb", "Gear", parts, BONES, weights)
    j, blob, img = read_vrm(src)
    top = img["M00_001_Tops_01"].convert("RGBA"); a = np.asarray(top).astype(np.float32); s = a[..., :3]
    knit = ((s.max(-1) < 92) & (np.arange(a.shape[0])[:, None] > a.shape[0] * .34))[..., None]
    vest = np.asarray(tint(top, (14, 34, 44), (120, 214, 214), 1.5)).astype(np.float32)[..., :3]; shirt = np.asarray(tint(top, (112, 84, 70), (252, 242, 220))).astype(np.float32)[..., :3]
    a[..., :3] = np.where(knit, vest, shirt); Image.fromarray(a.astype(np.uint8)).resize((1024, 1024), Image.LANCZOS).save(OUT / "explorer_top.png")
    tint(img["M00_001_Bottoms_01"], (52, 40, 36), (235, 205, 160), 1.7).save(OUT / "explorer_trousers.png")
    tint(img["M00_001_Shoes_01"], (44, 26, 20), (240, 160, 100), 1.6).save(OUT / "explorer_boots.png")
    tint(img["M00_000_EyeIris_00"], (64, 18, 14), (255, 214, 72), 1.9).save(OUT / "explorer_iris.png")
    slim(j, blob, {"M00_001_Tops_01", "M00_001_Bottoms_01", "M00_001_Shoes_01", "M00_000_EyeIris_00"})
if __name__ == "__main__": main(sys.argv[1])

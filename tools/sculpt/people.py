"""What the sculpted people share: a belt, boots, the scrap blade, and reading and repainting VRoid samples."""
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

def belt(p):
    e, _ = ering(p, 0, .166, .140)
    return smax(np.abs(e) - .010, np.abs(p[..., 1] - 1.172) - .024, .006)
def pouches(p):
    d = np.full(p.shape[:-1], 9., np.float32)
    for x, z, s in ((-.178, -.055, 1.), (-.185, .040, 1.1), (.186, .05, 1.)):
        d = np.minimum(d, smin(box(p, (x, 1.115, z), (.026, .045 * s, .036), .014), box(p, (x * 1.03, 1.145, z), (.028, .018, .040), .010), .004))
    return d
# Boots are sculpted for one leg and mirrored, because the legs almost touch in the T-pose.
shaft = lambda p: np.hypot(p[..., 0] - .052, (p[..., 2] - .045) * .80)
calf = lambda y: .053 + .026 * np.clip((y - .08) / .26, 0, 1) ** .8      # narrow at the ankle
def boot(p):
    e, y = shaft(p), p[..., 1]
    b = smax(np.abs(e - calf(y)) - .008, np.abs(y - .25) - .165, .008)
    for c in (.13, .385): b = np.minimum(b, np.hypot(e - calf(c) - .006, y - c) - .010)
    return b
def guard(p):
    return smax(smax(np.abs(shaft(p) - calf(p[..., 1]) - .013) - .0055, np.abs(p[..., 1] - .285) - .10, .008), p[..., 2] - .012, .008)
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

def split(f, boxes, h):
    vs, ns, ts, n = [], [], [], 0
    for lo, hi in boxes:
        v, m, t = mesh(f, lo, hi, h); vs.append(v); ns.append(m); ts.append(t + n); n += len(v)
    return np.concatenate(vs), np.concatenate(ns), np.concatenate(ts)

def tint(img, dark, light, gain=1.):
    """Repaints an image between two colours by its brightness, keeping alpha and the painted folds."""
    a = np.asarray(img.convert("RGBA")).astype(np.float32); y = np.clip((a[..., :3] @ V(.3, .59, .11)) / 255 * gain, 0, 1)[..., None]
    a[..., :3] = V(*dark) * (1 - y) + V(*light) * y; return Image.fromarray(a.astype(np.uint8))

def slim(j, blob, repainted, out_name, painted={}):
    """Writes the body without the VRM extras, normal maps and pictures the game replaces. `painted` swaps a picture for new PNG data."""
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
    for i in images:
        if i["name"] in painted:
            out.extend(b"\0" * (-len(out) % 4)); views.append({"buffer": 0, "byteOffset": len(out), "byteLength": len(painted[i["name"]])})
            out.extend(painted[i["name"]]); i.update(bufferView=len(views) - 1, mimeType="image/png")
        else: i["bufferView"] = move(i["bufferView"])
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

def accessor(j, blob, i):
    """The numbers behind one glTF accessor."""
    a = j["accessors"][i]; b = j["bufferViews"][a["bufferView"]]; n = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4}[a["type"]]
    t = {5121: np.uint8, 5123: np.uint16, 5125: np.uint32, 5126: np.float32}[a["componentType"]]
    o = b.get("byteOffset", 0) + a.get("byteOffset", 0); step = b.get("byteStride") or n * np.dtype(t).itemsize
    raw = np.frombuffer(blob, np.uint8)[o:o + step * a["count"]]
    rows = np.lib.stride_tricks.as_strided(raw, (a["count"], n * np.dtype(t).itemsize), (step, 1))
    return np.ascontiguousarray(rows).view(t).reshape(a["count"], n)

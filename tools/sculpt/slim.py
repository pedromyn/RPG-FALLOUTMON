"""Makes light copies of the models for the playable build.

The sculpts are far denser than the game can show. This removes triangles where the surface hardly changes,
joins what has one colour, keeps bones, colours by part, texture places and face shapes, and writes the copies to another folder.
The models in godot/showcase/ stay as they are.

    pip install numpy meshoptimizer
    python tools/sculpt/slim.py godot/showcase build/showcase
"""
import ctypes
import json
import os
import struct
import sys

import meshoptimizer as mo
import numpy as np
from meshoptimizer._loader import lib

# The package leaves this call undescribed, and its sizes then arrive cut in half.
_f, _u, _s = ctypes.POINTER(ctypes.c_float), ctypes.POINTER(ctypes.c_uint), ctypes.c_size_t
lib.meshopt_simplifyWithAttributes.argtypes = [_u, _u, _s, _f, _s, _s, _f, _s, _f, _s, ctypes.POINTER(ctypes.c_ubyte), _s, ctypes.c_float, ctypes.c_uint, _f]
lib.meshopt_simplifyWithAttributes.restype = _s

KIND = {5120: np.int8, 5121: np.uint8, 5122: np.int16, 5123: np.uint16, 5125: np.uint32, 5126: np.float32}
WIDE = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4, "MAT4": 16}
# How far the surface may move, in metres, and the part of the triangles to aim for.
FIGURE = (0.0025, 0.16)
SCENERY = (0.006, 0.16)
# What a turned surface costs, as if it had moved this far.
BEND = 0.02
# What stands far away or is very large may move more.
MORE = {"railtown": 0.020, "mapinguard": 0.008, "basinback": 0.004, "city": 0.008, "pharnacle": 0.006, "ladeira": 0.008, "vao": 0.012}
# Large places keep a smaller part.
FEWER = {"vao": 0.10, "railtown": 0.075, "basinback": 0.12}


def read(path):
    data = open(path, "rb").read()
    size = struct.unpack("<I", data[12:16])[0]
    return json.loads(data[20:20 + size]), data[20 + size + 8:]


def accessor(doc, blob, i):
    a = doc["accessors"][i]
    kind, wide = KIND[a["componentType"]], WIDE[a["type"]]
    if "bufferView" not in a:
        out = np.zeros((a["count"], wide), kind)
    else:
        view = doc["bufferViews"][a["bufferView"]]
        start = view.get("byteOffset", 0) + a.get("byteOffset", 0)
        item = wide * np.dtype(kind).itemsize
        stride = view.get("byteStride", item)
        raw = np.frombuffer(blob, np.uint8, stride * (a["count"] - 1) + item, start)
        rows = np.lib.stride_tricks.as_strided(raw, (a["count"], item), (stride, 1))
        out = np.ascontiguousarray(rows).view(kind).reshape(a["count"], wide)
    if "sparse" in a:
        out = out.copy()
        s = a["sparse"]
        def part(v, k, w):
            view = doc["bufferViews"][v["bufferView"]]
            return np.frombuffer(blob, k, s["count"] * w, view.get("byteOffset", 0) + v.get("byteOffset", 0)).reshape(-1, w)
        out[part(s["indices"], KIND[s["indices"]["componentType"]], 1)[:, 0]] = part(s["values"], kind, wide)
    return out


def simplify(points, normals, index, error, share):
    """The index of fewer triangles over the same vertices."""
    scale = float(mo.simplify_scale(points))
    if scale <= 0.0:
        return index
    out = np.zeros(len(index), np.uint32)
    lost = np.zeros(1, np.float32)
    n = mo.simplify_with_attributes(out, index, points, normals, np.full(3, BEND / scale, np.float32),
        target_index_count=max(36, int(len(index) * share) // 3 * 3), target_error=error / scale, result_error=lost)
    return out[:n].copy() if n else index


def slim(src, dst):
    doc, blob = read(src)
    name = os.path.splitext(os.path.basename(src))[0]
    error, share = FIGURE if doc.get("skins") else SCENERY
    error = MORE.get(name, error)
    share = FEWER.get(name, share)
    before = after = 0
    fresh, made = [], {}

    def keep(i):                       # an accessor as it was
        if i not in made:
            made[i] = add(accessor(doc, blob, i), doc["accessors"][i])
        return made[i]

    def add(values, like):
        a = {k: v for k, v in like.items() if k not in ("bufferView", "byteOffset", "count", "min", "max", "sparse")}
        a["count"] = len(values)
        if like["type"] == "VEC3" or "min" in like:
            a["min"], a["max"] = values.min(0).tolist(), values.max(0).tolist()
        fresh.append((a, np.ascontiguousarray(values).tobytes()))
        return len(fresh) - 1

    names = [m.get("name", str(i)) for i, m in enumerate(doc.get("materials", []))]
    for mesh in doc["meshes"]:
        pieces, groups = [], {}
        for p in mesh["primitives"]:
            index = accessor(doc, blob, p["indices"])[:, 0].astype(np.uint32)
            before += len(index) // 3
            at = {k: accessor(doc, blob, i) for k, i in p["attributes"].items()}
            if not name.endswith("_body") and not p.get("targets") and len(index) > 600:
                points = np.ascontiguousarray(at["POSITION"], np.float32)
                index = simplify(points, np.ascontiguousarray(at["NORMAL"], np.float32), index, error, share)
            after += len(index) // 3
            # parts of one colour become one piece: a head of hair came as a hundred strands, each drawn by itself
            key = None if p.get("targets") or "material" not in p else (names[p["material"]], tuple(sorted((k, doc["accessors"][i]["componentType"]) for k, i in p["attributes"].items())))
            if key in groups:
                first = groups[key]
                used, index = np.unique(index, return_inverse=True)
                first[2] = np.concatenate([first[2], index.astype(np.uint32) + len(first[1]["POSITION"])])
                first[1] = {k: np.concatenate([v, at[k][used]]) for k, v in first[1].items()}
                continue
            used, index = np.unique(index, return_inverse=True)
            piece = [p, {k: v[used] for k, v in at.items()}, index.astype(np.uint32), used]
            pieces.append(piece)
            if key:
                groups[key] = piece
        mesh["primitives"] = [x[0] for x in pieces]
        for p, at, index, used in pieces:
            p["attributes"] = {k: add(v, doc["accessors"][p["attributes"][k]]) for k, v in at.items()}
            for t in p.get("targets", []):
                for k in t:
                    t[k] = add(accessor(doc, blob, t[k])[used], doc["accessors"][t[k]])
            p["indices"] = add(index.reshape(-1, 1), {"componentType": 5125, "type": "SCALAR"})
    for s in doc.get("skins", []):
        if "inverseBindMatrices" in s:
            s["inverseBindMatrices"] = keep(s["inverseBindMatrices"])
    for a in doc.get("animations", []):
        for s in a["samplers"]:
            s["input"], s["output"] = keep(s["input"]), keep(s["output"])
    views, body = [], bytearray()

    def store(raw):
        body.extend(b"\0" * (-len(body) % 4))
        views.append({"buffer": 0, "byteOffset": len(body), "byteLength": len(raw)})
        body.extend(raw)
        return len(views) - 1

    for i in doc.get("images", []):
        if "bufferView" in i:
            v = doc["bufferViews"][i["bufferView"]]
            i["bufferView"] = store(blob[v.get("byteOffset", 0):v.get("byteOffset", 0) + v["byteLength"]])
    for a, raw in fresh:
        a["bufferView"] = store(raw)
    body.extend(b"\0" * (-len(body) % 4))
    doc["accessors"], doc["bufferViews"], doc["buffers"] = [a for a, _ in fresh], views, [{"byteLength": len(body)}]
    text = json.dumps(doc, separators=(",", ":")).encode()
    text += b" " * (-len(text) % 4)
    with open(dst, "wb") as f:
        f.write(struct.pack("<4sII", b"glTF", 2, 28 + len(text) + len(body)))
        f.write(struct.pack("<I4s", len(text), b"JSON") + text + struct.pack("<I4s", len(body), b"BIN\0") + body)
    print("%-22s %8d to %7d triangles" % (name, before, after), flush=True)
    return before, after


if __name__ == "__main__":
    src, dst, only = sys.argv[1], sys.argv[2], sys.argv[3:]
    os.makedirs(dst, exist_ok=True)
    total = [slim(os.path.join(src, f), os.path.join(dst, f)) for f in sorted(os.listdir(src)) if f.endswith(".glb") and (not only or f[:-4] in only)]
    print("all together", sum(t[0] for t in total), "to", sum(t[1] for t in total))

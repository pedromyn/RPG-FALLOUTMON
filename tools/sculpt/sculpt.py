"""Signed distance shapes, surface nets and a small glTF writer shared by the sculpting scripts."""
import json, struct
import numpy as np

V = lambda *a: np.array(a, dtype=np.float32)
L = lambda p: np.sqrt((p * p).sum(-1))

def ell(p, c, r):
    r = V(*r); q = p - V(*c)
    k0 = L(q / r); k1 = L(q / (r * r))
    return k0 * (k0 - 1) / np.maximum(k1, 1e-6)
def cap(p, a, b, r0, r1=None):
    r1 = r0 if r1 is None else r1
    a, b = V(*a), V(*b); ab = b - a
    t = np.clip(((p - a) @ ab) / (ab @ ab), 0, 1)
    return L(p - a - t[..., None] * ab) - (r0 + (r1 - r0) * t)
def smin(a, b, k):
    h = np.clip(.5 + .5 * (b - a) / k, 0, 1)
    return b + (a - b) * h - k * h * (1 - h)
smax = lambda a, b, k: -smin(-a, -b, k)
def cyl(p, y0, y1, r, rnd=.012):
    d = np.stack([np.hypot(p[..., 0], p[..., 2]) - r + rnd, np.abs(p[..., 1] - (y0 + y1) / 2) - (y1 - y0) / 2 + rnd], -1)
    return np.minimum(d.max(-1), 0) + L(np.maximum(d, 0)) - rnd
sx = lambda p: np.concatenate([np.abs(p[..., :1]), p[..., 1:]], -1)

# ---- surface nets ------------------------------------------------------
def sparse(f, ax, n, b=8):
    """The distances on a grid, worked out only in blocks that the surface can pass through. The rest gets its sign alone."""
    m = [-(-k // b) * b for k in n]; h = ax[0][1] - ax[0][0]; ax = [a[0] + h * np.arange(k, dtype=np.float32) for a, k in zip(ax, m)]
    c = np.stack(np.meshgrid(*[a[::b] + h * (b - 1) / 2 for a in ax], indexing="ij"), -1).reshape(-1, 3); d = np.concatenate([f(c[i:i + 200000]) for i in range(0, len(c), 200000)])
    D = np.where(d < 0, -1., 1.).astype(np.float32)[:, None] * np.full((1, b ** 3), 9, np.float32); near = np.flatnonzero(np.abs(d) < h * b * 1.6)
    o = (np.stack(np.meshgrid(*[np.arange(b)] * 3, indexing="ij"), -1).reshape(-1, 3) - (b - 1) / 2) * h
    for i in range(0, len(near), 400): k = near[i:i + 400]; D[k] = f((c[k][:, None] + o[None]).astype(np.float32))
    g = [k // b for k in m]; return D.reshape(*g, b, b, b).transpose(0, 3, 1, 4, 2, 5).reshape(m)[:n[0], :n[1], :n[2]]
def mesh(f, lo, hi, h, quick=False):
    lo, hi = V(*lo), V(*hi); n = np.ceil((hi - lo) / h).astype(int) + 1
    ax = [lo[i] + h * np.arange(n[i], dtype=np.float32) for i in range(3)]
    if quick: D = sparse(f, ax, n)
    else: P = np.stack(np.meshgrid(*ax, indexing="ij"), -1); D = np.concatenate([f(P[i:i + 16]) for i in range(0, n[0], 16)]).astype(np.float32)
    S = D < 0
    cs = [(a, b, c) for a in (0, 1) for b in (0, 1) for c in (0, 1)]
    cut = lambda A, c: A[c[0]:n[0] - 1 + c[0], c[1]:n[1] - 1 + c[1], c[2]:n[2] - 1 + c[2]]
    acc = np.zeros((*(n - 1), 3), np.float32); cnt = np.zeros(n - 1, np.float32)
    for i, a in enumerate(cs):
        for b in cs[i + 1:]:
            if sum(abs(x - y) for x, y in zip(a, b)) != 1: continue
            da, db = cut(D, a), cut(D, b); m = (da < 0) != (db < 0)
            t = np.where(m, da / np.where(m, da - db, 1), 0)
            acc += m[..., None] * (V(*a) + t[..., None] * (V(*b) - V(*a))); cnt += m
    on = cnt > 0; idx = np.full(on.shape, -1); idx[on] = np.arange(on.sum())
    v = lo + h * (np.argwhere(on) + acc[on] / cnt[on][:, None]); tris = []
    for k in range(3):
        u, w = (k + 1) % 3, (k + 2) % 3
        s0 = np.take(S, range(n[k] - 1), k); s1 = np.take(S, range(1, n[k]), k)
        e = np.argwhere(s0 != s1); e = e[(e[:, u] > 0) & (e[:, w] > 0) & (e[:, u] < n[u] - 1) & (e[:, w] < n[w] - 1)]
        du, dw = np.eye(3, dtype=int)[u], np.eye(3, dtype=int)[w]
        q = [idx[tuple((e - o).T)] for o in (du + dw, dw, 0 * du, du)]
        fl = s0[tuple(e.T)]; a, b, c, d = q
        b, d = np.where(fl, b, d), np.where(fl, d, b)
        tris += [np.stack([a, b, c], 1), np.stack([a, c, d], 1)]
    v = v.astype(np.float32); e = .002; nr = np.stack([f(v + V(*(e * (np.arange(3) == i)))) - f(v - V(*(e * (np.arange(3) == i)))) for i in range(3)], -1)
    return v, nr / np.maximum(L(nr)[:, None], 1e-9), np.concatenate(tris)

def thin(f, m, keep=.35):
    """Drops points that flat places do not need. f is the shape that m was made from. Needs `pip install fast-simplification`."""
    from fast_simplification import simplify
    v, t = simplify(m[0], m[2].astype(np.int32), 1 - keep); v = v.astype(np.float32); e = .003
    n = np.stack([f(v + V(*(e * (np.arange(3) == i)))) - f(v - V(*(e * (np.arange(3) == i)))) for i in range(3)], -1); return v, n / np.maximum(L(n)[:, None], 1e-9), t

# ---- glb ---------------------------------------------------------------
def write_scenery(path, parts):
    """Like write_glb, but without a skeleton and with one named mesh for each part."""
    blob = bytearray(); views, accs, meshes, total = [], [], [], 0
    def acc(a, ty, ct, target, mm=False):
        while len(blob) % 4: blob.append(0)
        views.append({"buffer": 0, "byteOffset": len(blob), "byteLength": a.nbytes, "target": target}); blob.extend(a.tobytes())
        accs.append({"bufferView": len(views) - 1, "componentType": ct, "count": len(a), "type": ty, **({"min": a.min(0).tolist(), "max": a.max(0).tolist()} if mm else {})}); return len(accs) - 1
    for name, (v, n, t, *uv) in parts.items():
        n = np.where(np.isfinite(n), n, 0); n[L(n) < .5] = (0, 1, 0); total += len(t)
        meshes.append({"name": name, "primitives": [{"attributes": {"POSITION": acc(v.astype(np.float32), "VEC3", 5126, 34962, True), "NORMAL": acc(n.astype(np.float32), "VEC3", 5126, 34962)}, "indices": acc(t.astype(np.uint32).ravel(), "SCALAR", 5125, 34963)}]})
        if uv: meshes[-1]["primitives"][0]["attributes"]["TEXCOORD_0"] = acc(uv[0].astype(np.float32), "VEC2", 5126, 34962)
    while len(blob) % 4: blob.append(0)
    g = {"asset": {"version": "2.0", "generator": "tools/sculpt"}, "scene": 0, "scenes": [{"nodes": list(range(len(meshes)))}], "nodes": [{"name": m["name"], "mesh": i} for i, m in enumerate(meshes)], "meshes": meshes, "accessors": accs, "bufferViews": views, "buffers": [{"byteLength": len(blob)}]}
    js = json.dumps(g).encode(); js += b" " * (-len(js) % 4)
    path.write_bytes(struct.pack("<III", 0x46546C67, 2, 28 + len(js) + len(blob)) + struct.pack("<II", len(js), 0x4E4F534A) + js + struct.pack("<II", len(blob), 0x004E4942) + blob)
    print(path.name, total, "triangles")

def write_glb(path, name, parts, bones, weights):
    """parts: name -> (vertices, normals, triangles[, uv]); bones: (name, parent index, rest position)."""
    blob = bytearray(); views, accs = [], []
    def add(b, target=None):
        while len(blob) % 4: blob.append(0)
        views.append({"buffer": 0, "byteOffset": len(blob), "byteLength": len(b), **({"target": target} if target else {})}); blob.extend(b); return len(views) - 1
    def acc(a, ty, ct, target=None, mm=False):
        accs.append({"bufferView": add(a.tobytes(), target), "componentType": ct, "count": len(a), "type": ty, **({"min": a.min(0).tolist(), "max": a.max(0).tolist()} if mm else {})}); return len(accs) - 1
    prims, mats, total = [], [], 0
    for name_of, m in parts.items():
        v, n, t = m[:3]; j, w = weights(name_of, v); total += len(t)
        at = {"POSITION": acc(v.astype(np.float32), "VEC3", 5126, 34962, True), "NORMAL": acc(n.astype(np.float32), "VEC3", 5126, 34962), "JOINTS_0": acc(j, "VEC4", 5121, 34962), "WEIGHTS_0": acc(w, "VEC4", 5126, 34962)}
        if len(m) > 3: at["TEXCOORD_0"] = acc(m[3], "VEC2", 5126, 34962)
        prims.append({"attributes": at, "indices": acc(t.astype(np.uint32).ravel(), "SCALAR", 5125, 34963), "material": len(mats)}); mats.append({"name": name_of, "pbrMetallicRoughness": {"metallicFactor": 0}})
    ibm = np.stack([np.eye(4, dtype=np.float32) for _ in bones])
    nodes = [{"name": name, "children": [1, 2]}, {"name": "Body", "mesh": 0, "skin": 0}]
    for i, (nm, pa, pos) in enumerate(bones):
        ibm[i, 3, :3] = -V(*pos); base = V(*bones[pa][2]) if pa is not None else V(0, 0, 0)
        nodes.append({"name": nm, "translation": (V(*pos) - base).astype(float).tolist()})
        kids = [k + 2 for k, b in enumerate(bones) if b[1] == i]
        if kids: nodes[-1]["children"] = kids
    ib = acc(ibm.reshape(-1, 16), "MAT4", 5126)
    g = {"asset": {"version": "2.0", "generator": "tools/sculpt"}, "scene": 0, "scenes": [{"nodes": [0]}], "nodes": nodes, "meshes": [{"name": name, "primitives": prims}],
         "materials": mats, "skins": [{"joints": [i + 2 for i in range(len(bones))], "inverseBindMatrices": ib, "skeleton": 2}], "accessors": accs, "bufferViews": views, "buffers": [{"byteLength": 0}]}
    while len(blob) % 4: blob.append(0)
    g["buffers"][0]["byteLength"] = len(blob); js = json.dumps(g).encode(); js += b" " * (-len(js) % 4)
    path.write_bytes(struct.pack("<III", 0x46546C67, 2, 28 + len(js) + len(blob)) + struct.pack("<II", len(js), 0x4E4F534A) + js + struct.pack("<II", len(blob), 0x004E4942) + blob)
    print(path.name, total, "triangles")

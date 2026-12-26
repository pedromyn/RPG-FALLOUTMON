"""Finds the shape of a dressed VRoid body, so that armour can be sculpted on it and bend with it.

Needs `pip install scipy`.
"""
from people import *
from scipy.ndimage import distance_transform_edt, gaussian_filter, map_coordinates
from scipy.spatial import cKDTree

class Body:
    """Points all over the clothed body, each with its normal and its bone weights."""
    def __init__(self, src, skip=("HAIR", "Face", "Eye", "AccessoryNeck"), exact=False):
        """`exact` leaves out the points of skipped materials too; without it they count when they share a mesh with the others."""
        j, blob, _ = read_vrm(src); get = lambda i: accessor(j, blob, i)
        self.names = [n.get("name", "") for n in j["nodes"]]; ps, ns, ws = [], [], []
        rng = np.random.default_rng(1)
        for node in j["nodes"]:
            if "mesh" not in node or "skin" not in node: continue
            joints = np.array(j["skins"][node["skin"]]["joints"])
            for prim in j["meshes"][node["mesh"]]["primitives"]:
                if any(s in j["materials"][prim["material"]]["name"] for s in skip): continue
                a = prim["attributes"]; v, n, w = get(a["POSITION"]), get(a["NORMAL"]), get(a["WEIGHTS_0"]); t = get(prim["indices"]).reshape(-1, 3)
                full = np.zeros((len(v), len(self.names)), np.float32); np.add.at(full, (np.arange(len(v))[:, None], joints[get(a["JOINTS_0"])]), w)
                area = L(np.cross(v[t[:, 1]] - v[t[:, 0]], v[t[:, 2]] - v[t[:, 0]])) / 2       # one point for every 3 mm square
                pick = np.repeat(np.arange(len(t)), np.ceil(area / 9e-6).astype(int)); b = rng.dirichlet((1, 1, 1), len(pick)).astype(np.float32)
                mix = lambda x: (x[t[pick]] * b[..., None]).sum(1)
                u = np.unique(t) if exact else slice(None); ps += [v[u], mix(v)]; ns += [n[u], mix(n)]; ws += [full[u], mix(full)]
        self.p, self.n, self.w = np.concatenate(ps), np.concatenate(ns), np.concatenate(ws); self.n /= np.maximum(L(self.n)[:, None], 1e-6)
    def weight(self, *bones):
        """How much each point hangs on bones whose names contain one of these."""
        return self.w[:, [i for i, n in enumerate(self.names) if any(b in n for b in bones)]].sum(1)
    def only(self, keep):
        b = object.__new__(Body); b.names = self.names; b.p, b.n, b.w = self.p[keep], self.n[keep], self.w[keep]; return b
    def skin(self, lo, hi, also=None, fill=.03, h=.005, soft=1.3):
        """The distance to the body inside a box, with creases narrower than `fill` closed and bumps evened out over `soft` steps. `also` adds a sculpted shape to it."""
        lo, hi = V(*lo) - fill * 1.6, V(*hi) + fill * 1.6; ax = [np.arange(lo[i], hi[i] + h, h, dtype=np.float32) for i in range(3)]
        g = np.stack(np.meshgrid(*ax, indexing="ij"), -1); far, near = cKDTree(self.p).query(g.reshape(-1, 3), k=6, workers=-1)
        side = ((g.reshape(-1, 1, 3) - self.p[near]) * self.n[near]).sum(-1).mean(1)
        d = np.where(side < 0, -far[:, 0], far[:, 0]).reshape(g.shape[:-1]).astype(np.float32)
        if also is not None: d = np.minimum(d, also(g))
        inside = d < fill; closed = np.where(inside, fill - (distance_transform_edt(inside) - .5) * h, d)
        closed = gaussian_filter(np.minimum(closed, d), soft)
        def f(p): return map_coordinates(closed, np.moveaxis((p - lo) / h, -1, 0), order=1, mode="nearest").astype(np.float32)
        return f
    def follow(self, v, bones, near=60):
        """Bone weights for sculpted points: those of the clothes right beneath them, evened out so that plates stay stiff."""
        some = slice(None, None, 12); far, i = cKDTree(self.p[some]).query(v, k=near, workers=-1); i = i * 12; k = 1 / (far + .02); k /= k.sum(1, keepdims=True)
        cols = [self.names.index(b[0]) for b in bones]; w = np.stack([(self.w[i, c] * k).sum(1) for c in cols], 1)
        return w / np.maximum(w.sum(1, keepdims=True), 1e-6)

def four(W):
    o = np.argsort(-W, 1)[:, :4]; w = np.take_along_axis(W, o, 1); return o.astype(np.uint8), (w / w.sum(1, keepdims=True)).astype(np.float32)

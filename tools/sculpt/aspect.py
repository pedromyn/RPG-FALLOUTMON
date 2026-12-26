"""What the sculptures of the giant aspects share: rounded shapes and flat faces on one skeleton, worked out on all processors.

    a = Aspect("vitral"); a.bone("root", None, (0, 0, 0)); a.shape("skin", f, lo, hi, .03, "root"); a.faces("root").box("gold", ...); a.write()

A bone may also be a function that takes points and returns {bone: weight}. With both=True a shape is made for the side where x is
positive and mirrored; bones whose name ends in _ then get an l or an r. The creature looks along +z.
"""
from facets import Facets
from mapinguard import fur, least, most, turn_, unit
from ruined import rough
from seaside import *

at = lambda c: tuple(map(float, c))
every_ = lambda u, gap: ((u / gap + .5) % 1 - .5) * gap
flip = lambda c: (-c[0], c[1], c[2])
def around(pts, pad): P = np.array(pts, float); return at(P.min(0) - pad), at(P.max(0) + pad)
def follow(names, pts, soft=.35):
    """For limbs: each point follows the piece of the line that it is nearest to, and near a joint both pieces."""
    P = [V(*p) for p in pts]; n = len(names); ln = [float(np.linalg.norm(b - a)) for a, b in zip(P, P[1:])]
    def w(v):
        best, u = np.full(len(v), 1e9), np.zeros(len(v))
        for i, (a, b) in enumerate(zip(P, P[1:])): t = np.clip(((v - a) @ (b - a)) / ln[i] ** 2, 0, 1); d = L(v - a - t[:, None] * (b - a)); m = d < best; best[m] = d[m]; u[m] = i + t[m]
        out = {}; k = np.clip(np.round(u), 1, n - 1) if n > 1 else u * 0; s = ss(-soft, soft, u - k)
        for i, nm in enumerate(names): out[nm] = np.where(k == i, s, 0) + np.where(k == i + 1, 1 - s, 0) if n > 1 else np.ones(len(v))
        return out
    return w
def blend(a, b, lo, hi, axis=2): return lambda v: (lambda k: {a: 1 - k, b: k})(ss(lo, hi, v[:, axis]))

JOB = []
def _one(i): f, lo, hi, h, keep = JOB[i]; m = mesh(f, lo, hi, h, True); return i, thin(f, m, keep) if len(m[2]) else m

class Aspect:
    def __init__(s, name, scale=1., light=1.):
        """scale: how large it is written, whatever units it was made in. light: how many of its triangles stay, for a creature that is met often."""
        s.name, s.scale, s.light, s.bones, s.jobs, s.flat = name, scale, light, [], [], []
    def bone(s, name, up, c): s.bones.append((name, None if up is None else [b[0] for b in s.bones].index(up), at(c)))
    def limb(s, names, up, pts):
        """A bone at each point but the last, each hanging on the one before. Returns what makes points follow them."""
        for n, c in zip(names, pts): s.bone(n, up, c); up = n
        return follow(names, pts)
    def limbs(s, names, up, pts, up_sided=False):
        """The same on both sides. The names must end in _."""
        for k, f in (("l", at), ("r", flip)): s.limb([n + k for n in names], up + k if up_sided else up, [f(c) for c in pts])
        return follow(names, pts)
    def shape(s, part, f, lo, hi, h, bone, keep=.3, both=False): s.jobs.append((part, f, lo, hi, h, bone, keep * s.light, both))
    def faces(s, bone, both=False): m = Facets(); s.flat.append((m, bone, both)); return m
    def _rows(s, bone, v, side=""):
        names = [b[0] for b in s.bones]; W = np.zeros((len(v), len(names)), np.float32); b = bone(v) if callable(bone) else {bone: 1.}
        for n, w in b.items(): W[:, names.index(n + side if n.endswith("_") else n)] += w
        return W
    def write(s):
        import multiprocessing as mp
        JOB[:] = [j[1:5] + (j[6],) for j in s.jobs]; order = sorted(range(len(JOB)), key=lambda i: -np.prod((V(*JOB[i][2]) - V(*JOB[i][1])) / JOB[i][3])); heap = {}
        with mp.get_context("fork").Pool(4) as pool: got = dict(pool.imap_unordered(_one, order, 1))
        def put(part, m, bone, both):
            v, n, t = m[:3]
            if not len(t): print("empty:", part); return
            L_ = heap.setdefault(part, [])
            if both: L_ += [(v, n, t, s._rows(bone, v, "l")), (v * V(-1, 1, 1), n * V(-1, 1, 1), t[:, ::-1], s._rows(bone, v, "r"))]
            else: L_.append((v, n, t, s._rows(bone, v)))
        for i, (part, *_, bone, keep, both) in enumerate(s.jobs): put(part, got[i], bone, both)
        for m, bone, both in s.flat:
            for part, x in m.done("").items(): put(part.lstrip("_"), x, bone, both)
        made, bind = {}, {}
        for k, L_ in heap.items(): o = np.cumsum([0] + [len(x[0]) for x in L_]); made[k] = (np.concatenate([x[0] for x in L_]).astype(np.float32), np.concatenate([x[1] for x in L_]), np.concatenate([x[2] + i for x, i in zip(L_, o)])); bind[k] = np.concatenate([x[3] for x in L_])
        def weights(part, v): W = bind[part]; o = np.argsort(-W, 1)[:, :4]; w = np.take_along_axis(W, o, 1); return o.astype(np.uint8), (w / np.maximum(w.sum(1, keepdims=True), 1e-6)).astype(np.float32)
        if s.scale != 1.: made = {k: (m[0] * np.float32(s.scale),) + tuple(m[1:]) for k, m in made.items()}; s.bones = [(n, up, at(V(*c) * s.scale)) for n, up, c in s.bones]
        print("heaviest:", *[f"{k} {len(m[2])}" for k, m in sorted(made.items(), key=lambda x: -len(x[1][2]))[:6]])
        write_glb(OUT / f"{s.name}.glb", s.name.capitalize(), made, s.bones, weights)

# ---- things that several of them have --------------------------------------------------------------
def orb(m, part, c, r, n=12):
    """A ball of flat faces, for lights and beads."""
    with m.at(*c): m.turned(part, [(r * np.sin(a), -r * np.cos(a)) for a in np.linspace(0, np.pi, n // 2 + 1)], n)
def crystal(m, parts, pts, r, n=5, off=0.):
    """A long crystal of flat faces along a line, in the shades of `parts` by turns, sharp at the end."""
    pts = [V(*p) for p in pts]; rows = []; u = None
    for i, p in enumerate(pts):
        t = unit(*(pts[min(i + 1, len(pts) - 1)] - pts[max(i - 1, 0)])); q = V(1, 0, 0) if abs(t[0]) < .8 else V(0, 0, 1); u = np.cross(t, q) if u is None else u - t * (u @ t); u = unit(*u); w = np.cross(t, u)
        rows.append([p + r[i] * (np.cos(a) * u + np.sin(a) * w) for a in off + np.arange(n) * 2 * np.pi / n])
    for i in range(len(rows) - 1):
        for j in range(n):
            q = [rows[i][j], rows[i][(j + 1) % n], rows[i + 1][(j + 1) % n], rows[i + 1][j]]; c = np.mean(q, 0) - (pts[i] + pts[i + 1]) / 2
            m.face(parts[(j * 2 + i) % len(parts)], *(q if r[i + 1] > .004 else q[:2] + [pts[i + 1]]), out=c)
def brick(m, part, x0, x1, y0, y1, z0, z1, b=.05):
    """A box with cut edges."""
    lo, hi = V(x0, y0, z0), V(x1, y1, z1); c = (lo + hi) / 2; h = (hi - lo) / 2; e = np.eye(3)
    for i in range(3):
        j, k = (i + 1) % 3, (i + 2) % 3
        for s in (-1, 1):
            q = [c + e[i] * s * h[i] + e[j] * u * (h[j] - b) + e[k] * w * (h[k] - b) for u, w in ((-1, -1), (1, -1), (1, 1), (-1, 1))]; m.face(part, *q, out=e[i] * s)
            for t in (-1, 1): p = lambda w, f: c + e[k] * w * (h[k] - b) + (e[i] * s * h[i] + e[j] * t * (h[j] - b) if f else e[i] * s * (h[i] - b) + e[j] * t * h[j]); m.face(part, p(-1, 1), p(1, 1), p(1, 0), p(-1, 0), out=e[i] * s + e[j] * t)
    for s in np.ndindex(2, 2, 2): s = np.array(s) * 2 - 1; m.face(part, *[c + s * (h - b) + e[i] * s[i] * b for i in range(3)], out=s)
def cells(seeds):
    """Breaks space into pieces, one round each seed. Returns for a piece and a gap the distance to its edge."""
    S = np.array(seeds, np.float32)
    def f(k, gap):
        others = [i for i in range(len(S)) if i != k]
        return lambda p: np.maximum.reduce([((p - (S[k] + S[i]) / 2) @ ((S[i] - S[k]) / np.linalg.norm(S[i] - S[k]))) for i in others]) + gap
    return f
def halo(m, c, r, own, wide=.020, bead=.085, light="web", lamp="lamp"):
    """The ten lights of the broken Tree, joined, behind the back: `own` is the aspect's own number, whose light is the largest. Seen from the front, 1 is the crown at the top."""
    P = [(0, 1.0), (.55, .72), (-.55, .72), (.55, .22), (-.55, .22), (0, 0), (.55, -.32), (-.55, -.32), (0, -.56), (0, -.98)]; q = [V(c[0] + x * r, c[1] + y * r, c[2]) for x, y in P]
    for a, b in ((1, 2), (1, 3), (1, 6), (2, 3), (2, 4), (2, 6), (3, 5), (3, 6), (4, 5), (4, 6), (4, 7), (5, 6), (5, 8), (6, 7), (6, 8), (6, 9), (7, 8), (7, 9), (8, 9), (9, 10)): m.tube(light, [q[a - 1], q[b - 1]], wide * r / 2, 4)
    for i, p in enumerate(q): orb(m, lamp, p, bead * r * (1.9 if i + 1 == own else 1.), 12)

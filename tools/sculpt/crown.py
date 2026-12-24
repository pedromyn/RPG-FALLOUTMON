"""Sculpts the last place, the impossible city, into godot/showcase/crown.glb: a porcelain face 200 m high with a piece broken out of it, an open hand to fight on, the band of the crown, and the rocks that carry the pieces of the other cities.

The head faces +Z, its chin is at y = 0. The hand lies on its back: the palm is at y = 0 round the origin, the fingers point to +Z.
Usage: python tools/sculpt/crown.py [name ...]      (names of whole things; the others are kept as they are in the file)
"""
import sys, multiprocessing as mp
import numpy as np
from sculpt import V, ell, cap, smin, smax, mesh, write_scenery
from railtown import OUT, read
from facets import Facets
TAU = 2 * np.pi
BREAK = [((1, 0, 0), 9), ((-.96, .27, 0), -86), ((0, 1, 0), 78), ((.55, .83, 0), 101), ((-.42, -.9, 0), -188), ((0, 0, 1), 0)]      # the piece that is gone lies within these planes: n . p > d

def face(p):
    s = p.copy(); s[..., 0] = np.abs(s[..., 0]); d = smin(ell(s, (0, 132, -6), (73, 80, 82)), ell(s, (0, 74, 12), (50, 74, 56)), 26); d = smin(d, cap(s, (0, 30, -12), (0, -60, -22), 34, 40), 14)
    d = smin(d, ell(s, (34, 78, 44), (20, 17, 18)), 14); d = smax(d, -ell(s, (29, 111, 80), (22, 12, 17)), 9); d = smin(d, cap(s, (10, 126, 76), (48, 126, 57), 4.4, 2.6), 9)      # cheeks, sockets, brows
    d = smin(d, cap(s, (0, 124, 74), (0, 88, 90), 5, 7.4), 6); d = smin(d, ell(s, (6.4, 86, 83), (5.4, 4.4, 6)), 3); d = smin(d, ell(s, (0, 22, 56), (15, 11, 12)), 11)       # nose and chin
    d = smin(d, smin(ell(s, (5.5, 61.6, 66), (13, 4.4, 9)), ell(s, (0, 53.4, 65), (13.5, 5.6, 10)), .8), 3.4)      # lips
    ear = smax(ell(s, (73, 104, -8), (8, 22, 15)), -ell(s, (79, 105, -4), (5, 14, 9)), 3); d = smin(d, ear, 4); return d
def lid(p): s = p.copy(); s[..., 0] = np.abs(s[..., 0]); e = ell(s, (29, 109, 59), (19, 18.4, 18.8)); return np.minimum(smax(e, -(s[..., 1] - 107.5 + .16 * (s[..., 0] - 29)), 1.5), smax(e, s[..., 1] - 96 - .012 * (s[..., 0] - 29) ** 2, 1.5))      # heavy lids, above and below
def gone(p): return np.max([d - p @ V(*n) for n, d in BREAK], 0)
def skull(p): return np.maximum(smin(face(p), lid(p), 2), -gone(p))
def inner(p): return np.maximum(face(p) + 7, gone(p) - 9)
SEEDS = np.random.default_rng(12).uniform((8, 80, 30), (82, 190, 80), (15, 3))
def splinter(k):
    def f(p):
        q = np.stack([np.sqrt(((p - V(*s)) ** 2).sum(-1)) for s in SEEDS]); near = np.min(np.delete(q, k, 0), 0); return np.max([face(p), -(face(p) + 6), gone(p), q[k] - near + 1.6], 0)
    return f
def head(): v, n, t = mesh(skull, (-90, -62, -96), (90, 222, 104), 2.1)[:3]; return {"visage": (v, n, t)}
def void(): return {"visage_void": mesh(inner, (-6, 60, -20), (90, 214, 92), 3.4)[:3]}
def eyes():
    m = Facets(); t = np.linspace(-np.pi / 2, np.pi / 2, 13)
    for s in (-1, 1):
        with m.at(s * 29, 109, 59): m.turned("", [(16.6 * np.cos(a) + 1e-3, 15.6 * np.sin(a)) for a in t], 24)
    return m.done("gaze")
def splinters():
    V_, N_, T_, n = [], [], [], 0; rng = np.random.default_rng(3)
    for k in range(len(SEEDS)):
        try: v, nn, t = mesh(splinter(k), (4, 70, -10), (90, 200, 100), 2.2)[:3]
        except Exception: continue
        if len(t) < 40: continue
        c = v.mean(0); out = V(c[0] - 10, .5 * (c[1] - 120), c[2] * .9); out /= np.linalg.norm(out); far = 16 + 34 * rng.random(); ax = rng.normal(size=3); ax /= np.linalg.norm(ax); a = rng.uniform(.2, .8); K = np.array([[0, -ax[2], ax[1]], [ax[2], 0, -ax[0]], [-ax[1], ax[0], 0]]); R = (np.eye(3) + np.sin(a) * K + (1 - np.cos(a)) * K @ K).astype(np.float32)
        V_.append((v - c) @ R.T + c + out * far); N_.append(nn @ R.T); T_.append(t + n); n += len(v)
    return {"splinter": (np.concatenate(V_).astype(np.float32), np.concatenate(N_).astype(np.float32), np.concatenate(T_))}
def palm(p):
    d = smin(ell(p, (0, -14, 0), (47, 23, 45)), ell(p, (30, -14, -8), (22, 15, 27)), 10); d = smin(d, cap(p, (0, -20, -34), (0, -66, -130), 25, 30), 16)
    for x, l, up in ((-31, .80, 15), (-10.5, .98, 3), (10.5, 1.02, 2), (31, .92, 11)):
        a, b, c, e = V(x, -12, 30), V(x * 1.22, -10.4, 30 + 32 * l), V(x * 1.34, -10 + up * .45, 30 + 58 * l), V(x * 1.36, -9.4 + up * 1.5, 30 + 82 * l); d = smin(d, np.minimum(np.minimum(cap(p, a, b, 11.4, 9.8), cap(p, b, c, 10, 9)), cap(p, c, e, 9, 7)), 5)
    d = smin(d, np.minimum(cap(p, (38, -14, -10), (64, -6, 14), 12, 10.5), cap(p, (64, -6, 14), (74, 9, 40), 10.2, 7.4)), 7); flat = p[..., 1]; return smax(d, np.where(np.hypot(p[..., 0], p[..., 2]) < 46, flat, flat - 30 * np.clip((np.hypot(p[..., 0], p[..., 2]) - 46) / 30, 0, 1)), 2)
def hand(): return {"palm": mesh(palm, (-58, -100, -164), (92, 32, 132), 2.4)[:3]}

def rock(seed):                                      # flat on top, 60 m wide and 40 m deep
    m = Facets(); g = np.random.default_rng(seed); n = 14; w = g.uniform(.86, 1.12, (6, n)); prof = [(2, -42), (9, -34), (18, -22), (25, -11), (30, -3), (30, 0)]; t = np.arange(n) * TAU / n
    P = [np.stack([r * w[i] * np.sin(t), t * 0 + y + (g.uniform(-2.5, 2.5, n) if i < 4 else 0), r * w[i] * np.cos(t)], 1) for i, (r, y) in enumerate(prof)]; m.grid("", P, True, True); [m.face("top", (0, 0, 0), P[-1][k - 1], P[-1][k], out=(0, 1, 0)) for k in range(n)]; return m.done("rock_" + "abc"[seed])
def band():                                          # of the crown, 95 m from its middle, with ten lights
    m = Facets(); m.turned("", [(86, -7), (92, -9), (95, -7), (94, -4), (94, 4), (97, 7), (93, 9), (86, 7)], 80); [m.turned("", [(r, y - 1), (r + 2.4, y), (r, y + 1)], 80) for r, y in ((94, -2.6), (94, 2.6))]
    for k in range(10):
        with m.at(turn=(k + .5) * TAU / 10): 
            with m.at(0, 0, 94, lean=np.pi / 2): m.turned("", [(8.4, -1), (8.2, 2), (6.4, 3)], 20); m.turned("light", [(6.5, 2), (5.6, 4.6), (3, 6.2), (0, 6.8)], 20)
    return m.done("diadem")
def seam():                                          # a step of light between two pieces of the street
    m = Facets(); m.box("", -5.6, 5.6, -.25, 0, -.5, .5); return m.done("seam")

BUILT = {"visage": head, "void": void, "gaze": eyes, "splinter": splinters, "palm": hand, "rock_a": lambda: rock(0), "rock_b": lambda: rock(1), "rock_c": lambda: rock(2), "diadem": band, "seam": seam}
def one(job): return BUILT[job]()
if __name__ == "__main__":
    path = OUT / "crown.glb"; only = sys.argv[1:]; jobs = [n for n in BUILT if not only or n in only]
    with mp.get_context("fork").Pool(4) as pool: made = {k: v for d in pool.imap_unordered(one, jobs, 1) for k, v in d.items()}
    print({k: len(m[2]) for k, m in made.items()}); old = {k: v for k, v in (read(path) if only and path.exists() else {}).items() if k not in made}; write_scenery(path, {**old, **made})

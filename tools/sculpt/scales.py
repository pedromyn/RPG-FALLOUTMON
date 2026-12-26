"""Sculpts Tubalanca into godot/showcase/tubalanca.glb: a hammerhead that weighs things, from the town of the judge. The other creatures that
were sculpted beside it were not liked (last in 6647d19); dwellers.py holds what took their place.
Usage: python tools/sculpt/scales.py      (needs numpy, scipy, pillow and fast-simplification)
"""
from strays import *

def slab(w, h, t, r=.004): return solid(lambda p: block(p, (0, 0, 0), (w, h, t), r), (-w - .01, -h - .01, -t - .01), (w + .01, h + .01, t + .01), min(w, h, t) * .8, .3)
def box_mesh(lo, hi, h=0, r=0):
    """A plain box of twelve triangles: there are hundreds of houses."""
    lo, hi = V(*lo), V(*hi); vs, ns, ts = [], [], []
    for a in range(3):
        for s in (-1, 1):
            b, c = (a + 1) % 3, (a + 2) % 3; q = np.zeros((4, 3), np.float32); q[:, a] = hi[a] if s > 0 else lo[a]; q[:, b] = [lo[b], hi[b], hi[b], lo[b]]; q[:, c] = [lo[c], lo[c], hi[c], hi[c]]
            ts += [[len(vs) * 4 + i for i in (t if s > 0 else t[::-1])] for t in ((0, 1, 2), (0, 2, 3))]; vs.append(q); ns.append(np.tile(V(*(s * (np.arange(3) == a))), (4, 1)))
    return np.concatenate(vs).astype(np.float32), np.concatenate(ns).astype(np.float32), np.array(ts, np.int64)
def merge(*ms): return inst_all([(m, V(0, 0, 0), np.eye(3, dtype=np.float32)) for m in ms])
def inst_all(xs):
    parts = [inst(m, [(c, R)]) for m, c, R in xs]; n = np.cumsum([0] + [len(q[0]) for q in parts])
    return np.concatenate([q[0] for q in parts]), np.concatenate([q[1] for q in parts]), np.concatenate([q[2] + k for q, k in zip(parts, n)])
def homes():
    """Three small buildings, one unit wide, that stand on y = 0: wall, roof and lit windows of each."""
    out = []
    for h, kind in ((1.35, 0), (2.3, 1), (1.1, 2)):
        wall = box_mesh((-.5, -.5, -.5), (.5, h, .5), .07, .03)
        if kind == 0: roof = solid(lambda p: np.maximum(np.maximum((np.abs(p[..., 0]) * .75 + p[..., 1] - h - .52) * .8, h - .02 - p[..., 1]), np.abs(p[..., 2]) - .62), (-.8, h - .1, -.7), (.8, h + .7, .7), .06, .35)
        elif kind == 1: roof = merge(box_mesh((-.58, h, -.58), (.58, h + .13, .58), .05), box_mesh((-.30, h, -.25), (.10, h + .42, .20), .06))
        else: roof = solid(lambda p: np.minimum(np.maximum(ell(p, (0, h, 0), (.56, .62, .56)), h - .02 - p[..., 1]), cap(p, (0, h + .5, 0), (0, h + .95, 0), .06, .02)), (-.7, h - .1, -.7), (.7, h + 1.05, .7), .055, .4)
        pane = box_mesh((-.13, -.16, -.03), (.13, .16, .03)); W = []
        for d in ((0, 0, 1), (1, 0, 0), (0, 0, -1), (-1, 0, 0)):
            F = frame(d)
            for y in np.arange(.35, h - .15, .50):
                for x in (-.22, .22): W.append((F @ V(x, y, .505), F))
        out.append((wall, roof, inst(pane, W)))
    return out
def settle(P, name, places, bone, H=None):
    """Puts buildings on places (point, matrix, which building) as the parts <name>_wall, _roof and _pane."""
    H = H or homes()
    for i, k in enumerate(("wall", "roof", "pane")): P[f"{name}_{k}"] = (inst_all([(H[n][i], c, M.astype(np.float32)) for c, M, n in places]), 0, 0, 0, bone)

# ---- Tubalanca: the empty pan is the heavy one ----------------------------
def tubalanca():
    R = np.random.RandomState(15); YB = 1.760; TI = .13                                        # how far the beam leans
    Z = [-1.900, -1.500, -.900, -.300, .250, .650, .950]; W = [.030, .090, .230, .360, .370, .290, .200]; H = [.050, .120, .270, .410, .420, .310, .160]; sway_ = lambda z: YB + .05 * np.cos(z * 1.3)
    hull = lambda p: (lambda w, h: (np.hypot(p[..., 0] / w, (p[..., 1] - sway_(p[..., 2])) / h) - 1) * np.minimum(w, h) * .85)(lerp(p[..., 2], Z, W), lerp(p[..., 2], Z, H)); trunk = lambda p: smax(hull(p), np.maximum(-1.88 - p[..., 2], p[..., 2] - .94), .03)
    bq = lambda p: tilt(p, (0, YB, 1.000), 0, TI); beam = lambda p: (lambda q: smin(ell(q, (0, 0, -.02), (.330, .170, .300)), (lambda x: smax((np.hypot((q[..., 2] - .060 + .16 * np.minimum(x, 1.1) ** 2) / (.200 + .05 * ss(.75, 1.05, x)), q[..., 1] / (.092 + .055 * ss(.80, 1.08, x))) - 1) * .085, x - 1.100, .05))(np.abs(q[..., 0])), .07))(bq(p))
    MU = lambda p: ell(p, (0, YB - .300, .700), (.270, .190, .340)); whole = lambda p: smin(trunk(p), beam(p), .10); hide = lambda p: smax(whole(p), -MU(p), .018)
    fin = lambda p, pts, t: smax(poly(p[..., 2], p[..., 1], pts), np.abs(p[..., 0]) - t, .012)
    dors = lambda p: smax(poly(p[..., 2], p[..., 1], [(-.58, YB + .26), (.16, YB + .30), (-.20, YB + .72), (-.52, YB + 1.02)]), np.abs(p[..., 0]) - .045 * (1 - .75 * ss(YB + .3, YB + 1.0, p[..., 1])), .012); caud = lambda p: np.minimum(smax(poly(p[..., 2], p[..., 1], [(-1.90, YB - .02), (-1.62, YB + .02), (-1.98, YB + .52), (-2.32, YB + .86)]), np.abs(p[..., 0]) - .028, .01), smax(poly(p[..., 2], p[..., 1], [(-2.14, YB - .46), (-1.62, YB + .02), (-1.90, YB + .08), (-1.98, YB - .10)]), np.abs(p[..., 0]) - .028, .01))
    def pect(p): q = sx(p) - V(.300, YB - .200, .260); u = q[..., 0] * .80 - q[..., 1] * .60; n = q[..., 0] * .60 + q[..., 1] * .80; return smax(poly(q[..., 2], u, [(-.34, -.06), (.20, -.06), (-.16, .56), (-.58, .92)][::1]), np.abs(n) - .040 * (1 - .7 * ss(.1, .9, u)), .012)
    A = ((-.62, 1.04, -1.96), (.62, 2.30, 1.30)); HB = ((-1.20, 1.36, .58), (1.20, 2.16, 1.36)); bw = lambda v: (lambda k, t, u: {"head": k, "body": (1 - k) * (1 - t), "tail_1": (1 - k) * (t - u), "tail_2": (1 - k) * u})(ss(.70, .92, v[..., 2]), ss(-.30, -.80, v[..., 2]), ss(-1.10, -1.60, v[..., 2]))
    P = {"skin": (hide, (-1.20, 1.04, -1.96), (1.20, 2.30, 1.36), .0155, bw), "belly": (paint(hide, lambda p: np.maximum(p[..., 1] - sway_(p[..., 2]) + .14 + .03 * np.sin(p[..., 2] * 9), p[..., 2] - .80), .010), *A, .0110, bw), "dorsal": (dors, (-.10, 1.90, -.70), (.10, 2.86, .24), .0120, "body"), "caudal": (caud, (-.10, 1.20, -2.40), (.10, 2.70, -1.54), .0115, "tail_2"), "pec": (pect, (-1.20, .70, -.50), (1.20, 1.80, .60), .0130, "pec_")}
    # the visor of the judge, all the way across, and windows in the flanks
    P["visor"] = (lambda p: (lambda q: np.maximum(np.maximum(np.abs(beam(p) - .002) - .012, np.abs(q[..., 1] - .030) - .044), np.maximum(np.abs(q[..., 0]) - 1.02, .02 - q[..., 2] - .10 * np.abs(q[..., 0]))))(bq(p)), *HB, .0090, "head"); P["glare"] = (lambda p: (lambda q: np.maximum(np.maximum(np.abs(beam(p) - .010) - .012, np.abs(q[..., 1] - .030) - .015), np.maximum(np.abs(q[..., 0]) - .96, .04 - q[..., 2] - .10 * np.abs(q[..., 0]))))(bq(p)), *HB, .0068, "head")
    P["gum"] = (lambda p: np.maximum(np.abs(MU(p)) - .014, whole(p) - .004), (-.34, 1.20, .30), (.34, 1.70, 1.12), .0085, "head"); TH = []
    for a in np.arange(20) * 2 * np.pi / 20:
        d = V(np.sin(a), 0, np.cos(a)); c = V(0, YB - .300, .700) + d * V(.245, 0, .312); ys = np.linspace(-.25, .22, 200)[:, None] * V(0, 1, 0) + c; e = whole(ys); i = int(np.argmin(np.abs(e) + 9 * (ys[:, 1] > YB - .15))); TH.append((ys[i] + V(0, .02, 0), aim(tuple(-d * .15 + V(0, -1, 0)), .13 + .08 * (np.cos(a) > .3), .27)))
    P["tooth"] = (inst(spine(), TH), 0, 0, 0, "head"); WN, BD = [], []
    for z in np.arange(-1.10, .34, .110):
        for e in (-.10, .14, .40, .66):
            for s in (-1, 1):
                v, n = spots(trunk, (0, float(sway_(z)), z), [(s * np.cos(e), np.sin(e), 0)])
                if .22 < z + .02 or (abs(z + .2) < .36 and e > .6): continue
                (WN if R.rand() < .62 else BD).append((v[0], frame(tuple(n[0]))))
    P["pane"] = (inst(slab(.022, .034, .008), WN), 0, 0, 0, bw); P["blind"] = (inst(slab(.022, .034, .008), BD), 0, 0, 0, bw); P["gill"] = (paint(trunk, lambda p: np.maximum(np.minimum.reduce([np.abs(p[..., 2] - z - .25 * (p[..., 1] - YB)) for z in (.38, .47, .56, .65)]) - .013, np.abs(p[..., 1] - YB - .02) - .150), .014), (-.42, 1.54, .28), (.42, 1.98, .78), .0085, "body")
    # turrets where a shark has nothing
    pl = [(v - n * .02, upright(tuple(norm(0, 1, -.35)), .0) * V(k, k * m, k), h) for (z, k, m, h) in ((.44, .150, 1.0, 2), (.24, .105, 1.1, 0), (-.70, .150, 1.15, 2), (-.90, .105, 1., 0), (-1.08, .100, 1.1, 2), (-1.26, .070, 1., 2)) for v, n in [tuple(x[0] for x in spots(trunk, (0, float(sway_(z)), z), [(0, 1, 0)]))]]; settle(P, "tower", pl, bw)
    # the scales: hooks at the ends of the beam, three rods, a pan
    ends = [(lambda c: V(c[0], c[1], c[2]))(V(0, YB, 1.0) + V(s * 1.000 * np.cos(TI), s * 1.000 * np.sin(TI), -.100)) for s in (1, -1)]
    for j, (e, drop) in enumerate(zip(ends, (.820, .820))):
        pc = e - V(0, .100 + drop, 0); r = .360; bowl = lambda p, c=pc: smax(np.abs(ell(p, tuple(c + V(0, .14, 0)), (r, .220, r))) - .017, p[..., 1] - c[1] - .055, .006); lo, hi = tuple(pc - V(.42, .16, .42)), tuple(pc + V(.42, drop + .20, .42)); q = pc + V(0, .055, 0); A3 = np.arange(3) * 2 * np.pi / 3 + .5
        P[f"pan_{j}"] = (bowl, tuple(pc - V(.40, .14, .40)), tuple(pc + V(.40, .10, .40)), .0115, f"scale_{j}"); P[f"panrim_{j}"] = (lambda p, q=q: np.hypot(rr(p, (q[0], q[2])) - r * .925, p[..., 1] - q[1]) - .026, tuple(q - V(.40, .05, .40)), tuple(q + V(.40, .05, .40)), .0100, f"scale_{j}")
        P[f"rod_{j}"] = (lambda p, e=e, q=q: np.minimum.reduce([cap(p, tuple(e - V(0, .140, 0)), tuple(q + V(np.sin(a) * r * .92, 0, np.cos(a) * r * .92)), .0125) for a in A3] + [L(p - e + V(0, .140, 0)) - .042, np.hypot(np.hypot(p[..., 0] - e[0], p[..., 1] - e[1] + .080) - .050, p[..., 2] - e[2]) - .015]), lo, hi, .0095, f"scale_{j}")
        if j == 0: pcA = pc
    settle(P, "load", [(pcA + V(x, -.055 + .5 * k + 1.2 * (x * x + z * z), z), frame((np.sin(a), 0, np.cos(a))) * V(k, k * m, k), h) for x, z, a, k, m, h in ((0, .02, .3, .150, 1.5, 2), (.150, .06, .9, .110, 1.3, 0), (-.150, .03, -.5, .120, 1.2, 0), (.03, .190, .1, .105, 1.0, 0), (-.04, -.170, .2, .120, 1.35, 1), (.150, -.130, 1.2, .100, 1.2, 1), (-.170, -.140, .4, .095, 1., 2), (.180, .200, .5, .070, 1., 0), (-.160, .180, .8, .080, 1., 0))], "scale_0")
    B = [("root", None, (0, 0, 0)), ("body", 0, (0, YB, 0)), ("head", 1, (0, YB, .800)), ("tail_1", 1, (0, YB, -.560)), ("tail_2", 3, (0, YB, -1.340)), ("pec_l", 1, (.300, YB - .20, .20)), ("pec_r", 1, (-.300, YB - .20, .20))] + [(f"scale_{j}", 2, tuple(map(float, e - V(0, .06, 0)))) for j, e in enumerate(ends)]
    make("tubalanca", B, P, None, .24, lambda v, k: v * 1.04)

if __name__ == "__main__": tubalanca()

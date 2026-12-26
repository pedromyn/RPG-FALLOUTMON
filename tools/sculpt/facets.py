"""Builds crisp, light models from flat faces: walls with real openings, tiled roofs, turned shapes and tubes. For whole towns, where shapes cut from distances would be too heavy.

    m = Facets(); m.box("trim", -1, 1, 0, .2, 0, .1); parts = m.done("house")      # -> {"house_trim": (points, normals, triangles)}, for sculpt.write_scenery
"""
import numpy as np

A = lambda *a: np.array(a, dtype=float)
unit = lambda v: v / max(np.linalg.norm(v), 1e-9)
def bow(cx, w, y, rise, n=8):
    """The points of an arch from left to right, w to each side of cx, that starts at height y and rises by `rise`."""
    t = np.linspace(np.pi, 0, n + 1); return [(cx + w * np.cos(a), y + rise * np.sin(a)) for a in t]

class Facets:
    def __init__(s): s.p = {}; s.M = [np.eye(4)]
    # ---- where things go: with m.at(x, y, z, turn): ...
    def at(s, x=0., y=0., z=0., turn=0., lean=0., roll=0., size=1.):
        c, d = np.cos(turn), np.sin(turn); R = A([c, 0, d], [0, 1, 0], [-d, 0, c]); c, d = np.cos(lean), np.sin(lean); R = R @ A([1, 0, 0], [0, c, -d], [0, d, c]); c, d = np.cos(roll), np.sin(roll); R = R @ A([c, -d, 0], [d, c, 0], [0, 0, 1])
        T = np.eye(4); T[:3, :3] = R * size; T[:3, 3] = x, y, z; s.next = s.M[-1] @ T; return s
    def __enter__(s): s.M.append(s.next); return s
    def __exit__(s, *_): s.M.pop()
    def add(s, part, v, n, t):
        M = s.M[-1]; v = np.asarray(v, float) @ M[:3, :3].T + M[:3, 3]; n = np.asarray(n, float) @ M[:3, :3].T; n /= np.maximum(np.linalg.norm(n, axis=1, keepdims=True), 1e-9)
        L = s.p.setdefault(part, [[], [], [], 0]); L[0].append(v); L[1].append(n); L[2].append(np.asarray(t, int).reshape(-1, 3) + L[3]); L[3] += len(v)
    def done(s, name): return {name + ("_" + k if k else ""): (np.concatenate(a).astype(np.float32), np.concatenate(b).astype(np.float32), np.concatenate(c)) for k, (a, b, c, _) in s.p.items()}
    # ---- flat things. A face is seen from the side from which its points run clockwise, as Godot wants it in a glTF file: counter-clockwise there
    def face(s, part, *q, out=None):
        q = A(*q); n = unit(np.cross(q[1] - q[0], q[2] - q[0]))
        if out is not None and n @ A(*out) < 0: q = q[::-1]; n = -n
        s.add(part, q, np.tile(n, (len(q), 1)), [(0, i, i + 1) for i in range(1, len(q) - 1)])
    def box(s, part, x0, x1, y0, y1, z0, z1, no=""):
        """no: sides that nobody sees, out of the letters l r d u b f (left, right, down, up, back, front)."""
        c = lambda i, j, k: ((x0, x1)[i], (y0, y1)[j], (z0, z1)[k])
        for k, o, q in (("l", (-1, 0, 0), (c(0, 0, 0), c(0, 0, 1), c(0, 1, 1), c(0, 1, 0))), ("r", (1, 0, 0), (c(1, 0, 0), c(1, 1, 0), c(1, 1, 1), c(1, 0, 1))), ("d", (0, -1, 0), (c(0, 0, 0), c(1, 0, 0), c(1, 0, 1), c(0, 0, 1))),
                        ("u", (0, 1, 0), (c(0, 1, 0), c(0, 1, 1), c(1, 1, 1), c(1, 1, 0))), ("b", (0, 0, -1), (c(0, 0, 0), c(0, 1, 0), c(1, 1, 0), c(1, 0, 0))), ("f", (0, 0, 1), (c(0, 0, 1), c(1, 0, 1), c(1, 1, 1), c(0, 1, 1)))):
            if k not in no: s.face(part, *q, out=o)
    def slab(s, part, low, high, z0, z1, ends=True):
        """What lies between two lines with as many points each, from z0 to z1: arches, crests, gables."""
        for (a, b), (c, d) in zip(zip(low, low[1:]), zip(high, high[1:])):
            for z, o in ((z1, 1), (z0, -1)): s.face(part, (*a, z), (*b, z), (*d, z), (*c, z), out=(0, 0, o)) if abs(a[1] - c[1]) + abs(b[1] - d[1]) + abs(a[0] - c[0]) > 1e-6 else None
            u = A(b[0] - a[0], b[1] - a[1]); s.face(part, (*a, z0), (*b, z0), (*b, z1), (*a, z1), out=(u[1], -u[0], 0)); u = A(d[0] - c[0], d[1] - c[1]); s.face(part, (*c, z0), (*d, z0), (*d, z1), (*c, z1), out=(-u[1], u[0], 0))
        if ends:
            for a, c, o in ((low[0], high[0], -1), (low[-1], high[-1], 1)): s.face(part, (*a, z0), (*c, z0), (*c, z1), (*a, z1), out=(o, 0, 0)) if abs(a[1] - c[1]) > 1e-6 else None
    # ---- round things
    def grid(s, part, P, loop=False, flat=False, turn=False):
        """A net of points [rows][columns][3]; its front is where the rows go up and the columns to the right."""
        P = np.asarray(P, float)
        if loop: P = np.concatenate([P, P[:, :1]], 1)
        if turn: P = P[:, ::-1]
        r, c = P.shape[:2]
        if flat:
            for i in range(r - 1):
                for j in range(c - 1):
                    q = [P[i, j], P[i, j + 1], P[i + 1, j + 1], P[i + 1, j]]; q = [x for k, x in enumerate(q) if np.linalg.norm(x - q[k - 1]) > 1e-6]
                    if len(q) > 2: s.face(part, *q)
            return
        du = np.gradient(P, axis=1); dv = np.gradient(P, axis=0) if r > 1 else P * 0
        if loop: du[:, 0] = du[:, -1] = P[:, 1] - P[:, -2]
        n = np.cross(du, dv).reshape(-1, 3); k = np.arange(r * c).reshape(r, c); a, b, d, e = k[:-1, :-1].ravel(), k[:-1, 1:].ravel(), k[1:, 1:].ravel(), k[1:, :-1].ravel()
        n = np.where(np.linalg.norm(n, axis=1, keepdims=True) < 1e-9, A(0, 1, 0), n); s.add(part, P.reshape(-1, 3), n, np.concatenate([np.stack([a, b, d], 1), np.stack([a, d, e], 1)]))
    def turned(s, part, prof, n=16, flat=False, wave=None, off=0.):
        """Turned on a lathe round Y. prof: (radius, height), from the bottom up. wave(angle, row) changes the radius."""
        t = off + np.arange(n) * 2 * np.pi / n; f = wave or (lambda a, i: a * 0 + 1)
        s.grid(part, [np.stack([r * f(t, i) * np.sin(t), t * 0 + y, r * f(t, i) * np.cos(t)], 1) for i, (r, y) in enumerate(prof)], True, flat)
    def tube(s, part, pts, r, n=6):
        pts = [A(*p) for p in pts]; r = [r] * len(pts) if np.isscalar(r) else r; rows = []; u = None
        for i, p in enumerate(pts):
            t = unit(pts[min(i + 1, len(pts) - 1)] - pts[max(i - 1, 0)]); u = unit(np.cross(t, A(1, 0, 0) if abs(t[0]) < .8 else A(0, 0, 1))) if u is None else unit(u - t * (u @ t)); w = np.cross(t, u)
            rows.append([p + r[i] * (np.cos(a) * u + np.sin(a) * w) for a in np.arange(n) * 2 * np.pi / n])
        s.grid(part, rows, True)
    # ---- parts of houses
    def tiled(s, part, a, b, up, col=.40, row=.62, thick=.10):
        """Rows of round roof tiles: a to b is the eave from left to right, seen from outside, and `up` leads from it to the ridge."""
        a, b, up = A(*a), A(*b), A(*up); nu = max(2, round(np.linalg.norm(b - a) / col)) * 4; nr = max(1, round(np.linalg.norm(up) / row)); n = unit(np.cross(b - a, up)); h = A(0, .7, 1, .7)[np.arange(nu + 1) % 4] * thick
        for i in range(nr):
            q = [[a + (b - a) * j / nu + up * (i + v) / nr + n * (h[j] + .07 * (1 - v)) for j in range(nu + 1)] for v in (0, 1.02)]; s.grid(part, q)
            s.grid(part, [[x - n * (.07 + (h[j] if i == 0 else 0)) for j, x in enumerate(q[0])], q[0]])
    def opening(s, cx, w, y0, y1, rise, z, deep=.26, what="glass", frame=.13, shutters=False, sill=True):
        """Dresses a hole in a wall whose face is at z: a frame, and a door or a window at its back. y1 is where the arch starts."""
        n = 6; low = bow(cx, w, y1, rise, n); high = bow(cx, w + frame, y1, rise + frame, n); s.slab("trim", low, high, z - .02, z + .07, False)
        for k in (-1, 1): s.box("trim", *sorted((cx + k * w, cx + k * (w + frame))), y0, y1, z - .02, z + .07, "bd")
        if sill: s.box("trim", cx - w - frame - .06, cx + w + frame + .06, y0 - .12, y0, z - .02, z + .16, "b")
        b = z - deep + .05
        if what == "door":
            for k in (-1, 1):
                x0, x1 = sorted((cx + k * .02, cx + k * w)); s.box("door", x0, x1, y0, y1, b - .05, b, "bdlr"); m = .09
                for u, v in ((.06, .44), (.52, .94)): h = y1 - y0; s.box("door", x0 + m, x1 - m, y0 + h * u, y0 + h * v, b, b + .045, "b")
            q = bow(cx, w, y1 + .05, rise - .05, n); s.slab("glass", [(x, y1 + .05) for x, _ in q], q, b - .03, b - .01, False); s.box("trim", cx - w, cx + w, y1 - .03, y1 + .06, b - .02, b + .07, "blr")
        else:
            q = bow(cx, w, y1, rise, n); s.face("glass", (cx - w, y0, b), (cx + w, y0, b), *[(x, y, b) for x, y in q[::-1]], out=(0, 0, 1))
            s.box("trim", cx - .03, cx + .03, y0, y1 + rise - .02, b, b + .05, "bdu"); s.box("trim", cx - w, cx + w, y1 - .03, y1 + .03, b, b + .05, "blr"); m = y0 + (y1 - y0) * .5; s.box("trim", cx - w, cx + w, m - .025, m + .025, b, b + .05, "blr")
        if shutters:
            for k in (-1, 1):
                x0, x1 = sorted((cx + k * (w + .03), cx + k * (w * 1.95))); s.box("door", x0, x1, y0 + .02, y1 + .02, z + .02, z + .10, "b"); h = (y1 - y0) / 8
                for i in range(1, 8): s.box("door", x0 + .07, x1 - .07, y0 + h * i - .05, y0 + h * i + .05, z + .10, z + .13, "b")
    def pierced(s, part, x0, x1, y0, y1, holes, z0, z1):
        """A wall from z0 to z1 with arched holes [(cx, w, foot, arch start, rise)]."""
        holes = sorted(holes); x = x0
        for cx, w, a, b, rise in holes + [(x1, 0, y0, y0, 0)]:
            if cx - w > x + 1e-6: s.box(part, x, cx - w, y0, y1, z0, z1, "bdu")
            if w:
                if a > y0: s.box(part, cx - w, cx + w, y0, a, z0, z1, "bdlr")
                q = bow(cx, w, b, rise, 6); s.slab(part, q, [(u, y1) for u, _ in q], z0, z1, False)
            x = cx + w
    def rail(s, x0, x1, y, z0, z1, high=1.0, gap=.20, part="iron"):
        """An iron railing round a balcony that starts at the wall (z0) and reaches z1."""
        for h, t in ((high, .035), (.12, .022)): s.box(part, x0 - t, x1 + t, y + h - t, y + h + t, z1 - t, z1 + t); [s.box(part, x - t, x + t, y + h - t, y + h + t, z0, z1, "bf") for x in (x0, x1)]
        n = max(2, round((x1 - x0) / gap)); m = max(1, round((z1 - z0) / gap))
        for x, z in [(x0 + (x1 - x0) * i / n, z1) for i in range(n + 1)] + [(x, z0 + (z1 - z0) * i / m) for x in (x0, x1) for i in range(m)]: s.box(part, x - .014, x + .014, y, y + high, z - .014, z + .014, "ud")
    def urn(s, part, x, y, z, k=1.): 
        with s.at(x, y, z, size=k): s.turned(part, [(.20, 0), (.20, .10), (.09, .16), (.09, .24), (.21, .42), (.22, .56), (.12, .68), (.05, .74), (.09, .84), (0, .95)], 8)

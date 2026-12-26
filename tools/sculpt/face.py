"""Paints anime faces (open, blinking and happy, stacked in one sheet) and wraps them onto a head."""
import numpy as np
from PIL import Image, ImageDraw
from sculpt import V, L
import eyes

def patch(f, x, y, nx, ny, off, depth=(0, .7)):
    """A grid laid over the front of shape f, with UVs for a face picture. The front is looked for between the two depths."""
    gx, gy = np.meshgrid(np.linspace(*x, nx), np.linspace(*y, ny)); X = np.stack([gx, gy], -1).reshape(-1, 2).astype(np.float32)
    lo, hi = np.full(len(X), depth[0], np.float32), np.full(len(X), depth[1], np.float32)
    for _ in range(26):
        m = (lo + hi) / 2; ins = f(np.column_stack([X, m])) < 0; lo, hi = np.where(ins, m, lo), np.where(ins, hi, m)
    v = np.column_stack([X, lo]).astype(np.float32); e = .003
    nr = np.stack([f(v + V(*(e * (np.arange(3) == i)))) - f(v - V(*(e * (np.arange(3) == i)))) for i in range(3)], -1); nr /= np.maximum(L(nr)[:, None], 1e-9)
    uv = np.column_stack([(X[:, 0] - x[0]) / (x[1] - x[0]), (y[1] - X[:, 1]) / (y[1] - y[0])]).astype(np.float32)
    i = (np.arange(ny - 1)[:, None] * nx + np.arange(nx - 1)).ravel()
    return v + nr * off, nr, np.concatenate([np.stack([i, i + 1, i + nx + 1], 1), np.stack([i, i + nx + 1, i + nx], 1)]), uv

def sheet(x, y, s):
    """s: eye (cx, cy, rx, ry), iris (top, bottom), ink, brow, cheek (x, y, colour), mouth (y, kind), lid, pupil, lash.
    With style, the eyes come from eyes.py."""
    W = 1024; H = int(W * (y[1] - y[0]) / (x[1] - x[0])) // 4 * 4; out = Image.new("RGBA", (W, H * 3))
    for i, k in enumerate(("open", "blink", "happy")): out.paste(_frame(k, W, H, x, y, s), (0, H * i))
    return out

def _frame(kind, W, H, x, y, s):
    k = 2; ink = s["ink"]; im = Image.new("RGBA", (W * k, H * k), (*ink, 0)); d = ImageDraw.Draw(im); u = W * k / (x[1] - x[0])
    P = lambda a, b: ((a - x[0]) * u, (y[1] - b) * u)
    def E(cx, cy, rx, ry, c, dr=None): a, b = P(cx - rx, cy + ry), P(cx + rx, cy - ry); (dr or d).ellipse([*a, *b], fill=c)
    def arc(cx, cy, rx, ry, a0, a1, w): a, b = P(cx - rx, cy + ry), P(cx + rx, cy - ry); d.arc([*a, *b], a0, a1, fill=ink, width=int(w * u))
    def line(pts, c, w):
        q = [P(*p) for p in pts]; d.line(q, fill=c, width=int(w * u), joint="curve")
        for a, b in (q[0], q[-1]): r = w * u / 2; d.ellipse([a - r, b - r, a + r, b + r], fill=c)
    cx0, cy, rx, ry = s["eye"]; w = .0125
    for m in (-1, 1):
        cx = m * cx0
        if s.get("cheek"):
            a, b, c = s["cheek"]; E(m * a, b, .036, .020, c)
            for i in (-1, 0, 1): line([(m * a + i * .016 - .004, b - .007), (m * a + i * .016 + .004, b + .007)], tuple(int(v * .82) for v in c), .003)
        if s.get("bag"): E(cx, cy - ry * (.42 if kind == "open" else .34), rx * (1.10 if kind == "open" else .92), ry * (.92 if kind == "open" else .50), s["bag"])      # a tired shadow under the eye
        if s.get("style"): eyes.draw(im, P, u, m, kind, s); d = ImageDraw.Draw(im)
        elif kind == "open":
            eye = Image.new("RGBA", im.size); g = ImageDraw.Draw(eye); E(cx, cy, rx, ry, ink, g); E(cx, cy - ry * .07, rx * .86, ry * .86, (255, 251, 244), g)
            ix, iy, ax, ay = cx - m * rx * .08, cy - ry * .06, rx * .74, ry * .80
            iris = Image.new("RGBA", im.size); gi = ImageDraw.Draw(iris); (x0, y0), (x1, y1) = P(ix - ax, iy + ay), P(ix + ax, iy - ay); t0, t1 = map(np.array, s["iris"])
            for yy in range(int(y0), int(y1) + 1):
                t = min(1, max(0, (yy - y0) / (y1 - y0) * 1.25 - .15)); gi.line([x0, yy, x1, yy], fill=(*(t0 + (t1 - t0) * t).astype(int).tolist(), 255))
            mk = Image.new("L", im.size); ImageDraw.Draw(mk).ellipse([x0, y0, x1, y1], fill=255); eye.paste(iris, (0, 0), mk); g = ImageDraw.Draw(eye)
            dark = tuple(int(v * .35) for v in s["iris"][0])
            if s.get("pupil") == "bolt":
                g.polygon([P(ix + a * rx, iy + b * ry) for a, b in ((.12, .52), (-.34, -.06), (-.04, -.06), (-.14, -.52), (.34, .10), (.04, .10))], fill=dark)
            elif s.get("pupil") == "slit": E(ix, iy, ax * .22, ay * .74, dark, g)
            elif s.get("pupil") == "bar": E(ix, iy, ax * .72, ay * .30, dark, g)
            else: E(ix, iy, ax * .50, ay * .52, dark, g)
            if s.get("lid"):      # a heavy eyelid in the skin's colour
                c, f = s["lid"]; top = cy + ry * f; clip = Image.new("L", im.size); ImageDraw.Draw(clip).ellipse([*P(cx - rx, cy + ry), *P(cx + rx, cy - ry)], fill=255)
                lid = Image.new("RGBA", im.size); gl = ImageDraw.Draw(lid); sl = m * s.get("tilt", 0)
                gl.polygon([P(cx - rx * 1.1, cy + ry * 1.1), P(cx + rx * 1.1, cy + ry * 1.1), P(cx + rx * 1.1, top + sl), P(cx - rx * 1.1, top - sl)], fill=c)
                gl.line([P(cx - rx * 1.1, top - sl), P(cx + rx * 1.1, top + sl)], fill=ink, width=int(w * 1.6 * u)); a = np.minimum(np.asarray(lid.getchannel("A")), np.asarray(clip)); eye.paste(lid, (0, 0), Image.fromarray(a)); g = ImageDraw.Draw(eye)
                hy = top - ry * .26
            else: hy = cy + ry * .40
            E(ix - rx * .30, hy, rx * .28, ry * (.26 if not s.get("lid") else .17), (255, 255, 255), g); E(ix + rx * .32, cy - ry * .44, rx * .15, ry * .14, (255, 250, 230), g)
            im.alpha_composite(eye); d = ImageDraw.Draw(im)
            if not s.get("lid"): arc(cx, cy + ry * .03, rx * 1.08, ry * 1.04, 200, 340, w * 1.4)
            if s.get("lash"):
                for i in range(s["lash"]): line([(cx + m * rx * .90, cy + ry * (.52 - i * .24)), (cx + m * rx * (1.26 - i * .06), cy + ry * (.74 - i * .34))], ink, w * .8)
        elif kind == "blink": arc(cx, cy - ry * .08, rx * .94, ry * .44, 15, 165, w * 1.2)
        else: arc(cx, cy - ry * .2, rx * .90, ry * .66, 195, 345, w * 1.3)
        if s.get("brow"):
            c, by, sl, bw = s["brow"]; line([(cx - rx * .5, by - m * sl * -1 * -1), (cx + rx * .5, by + m * sl)], c, bw)
    my, mk = s["mouth"]
    if mk == "none": pass
    elif kind == "happy":
        z = s.get("grin", .036); a, b = P(-z, my + z), P(z, my - z * 1.15); d.pieslice([*a, *b], 0, 180, fill=ink); a, b = P(-z * .74, my + z * .8), P(z * .74, my - z * .86); d.pieslice([*a, *b], 0, 180, fill=(196, 48, 60)); E(0, my - z * .60, z * .42, z * .24, (255, 140, 126))
    elif mk == "cat":
        for m in (-1, 1): arc(m * .0185, my, .019, .018, 5, 175, .009)
    elif mk == "wide": arc(0, my + .03, .085, .048, 25, 155, .010)
    elif mk == "small": arc(0, my + .008, .022, .018, 20, 160, .010)
    elif mk == "wobble": line([(t, my + .010 * np.sin(t * 125)) for t in np.linspace(-.055, .055, 30)], ink, .010)
    elif mk == "smirk": line([(-.045, my - .004), (0, my - .010), (.045, my + .008)], ink, .011)
    if s.get("fang") and kind != "happy":
        for a in s["fang"]: d.polygon([P(a - .010, my - .006), P(a + .010, my - .006), P(a, my - .030)], fill=(255, 252, 240))
    return im.resize((W, H), Image.LANCZOS)

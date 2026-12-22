"""Sculpts Kilnip (the living clay kiln) and writes godot/showcase/kilnip.glb.

The body is described with signed distance functions, so every join is rounded,
then turned into a mesh with surface nets and bound to a small skeleton.
Usage: python tools/sculpt/kilnip.py   (needs numpy and pillow)
"""
import pathlib
import numpy as np
from PIL import Image, ImageDraw
from sculpt import *

OUT = pathlib.Path(__file__).resolve().parents[2] / "godot/showcase/kilnip.glb"
# ---- parts -------------------------------------------------------------
def head(p):  return ell(p, (0, .715, 0), (.345, .285, .315))
def torso(p): return ell(p, (0, .36, 0), (.265, .27, .25))
def core(p):  return smin(head(p), torso(p), .10)
def legs(p):  q = sx(p); return smin(ell(q, (.135, .085, .045), (.098, .085, .135)), cap(q, (.13, .12, 0), (.13, .22, 0), .085), .05)
def arms(p):  q = sx(p); return cap(q, (.225, .425, .06), (.345, .325, .13), .055, .07)
TAIL = [(0, .22, -.20), (0, .20, -.33), (0, .27, -.42), (0, .38, -.44)]
def tail(p):
    d = cap(p, TAIL[0], TAIL[1], .085, .065)
    d = smin(d, cap(p, TAIL[1], TAIL[2], .065, .052), .02)
    return smin(d, cap(p, TAIL[2], TAIL[3], .052, .036), .02)
def ears(p):
    q = sx(p) - V(.335, .815, -.02)
    ang = .5; x = q[..., 0] * np.cos(ang) + q[..., 1] * np.sin(ang); y = -q[..., 0] * np.sin(ang) + q[..., 1] * np.cos(ang)
    return np.hypot(np.hypot(x, y * .85) - .085, q[..., 2]) - .034
def chimney(p):
    d = smin(cyl(p, .93, 1.075, .115), cyl(p, 1.055, 1.10, .145, .02), .02)
    return smax(d, -cyl(p, 1.05, 1.3, .088, .01), .012)
DOOR = (.315, .088)            # height of the arch centre, half width
def arch(p):
    x, y = np.abs(p[..., 0]), p[..., 1] - DOOR[0]
    up = np.hypot(x, y) - DOOR[1]
    q = np.stack([x - DOOR[1], np.abs(y + .045) - .045], -1)
    return np.where(y > 0, up, np.minimum(q.max(-1), 0) + L(np.maximum(q, 0)))
front = lambda p: .02 - p[..., 2]

def clay(p):
    d = smin(core(p), chimney(p), .035)
    d = smin(d, ears(p), .022)
    d = smin(d, legs(p), .035)
    d = smin(d, arms(p), .035)
    d = smin(d, tail(p), .05)
    return smax(d, -np.maximum(np.maximum(arch(p), front(p)), -(core(p) + .085)), .012)

# Each drip: angle round the head, length below the rim of the glaze, half width.
DRIPS = [(.10, .050, .036), (.50, .085, .034), (-.36, .070, .040), (.98, .215, .042), (-.95, .250, .044), (1.45, .11, .038), (-1.42, .10, .036),
         (1.95, .26, .044), (-1.95, .19, .040), (2.45, .13, .038), (-2.45, .29, .044), (2.95, .21, .042)]
def glaze(p):
    th = np.arctan2(p[..., 0], p[..., 2]); y = p[..., 1]; line = .868 - y          # negative above the rim
    for a, l, w in DRIPS:
        u = np.abs((th - a + np.pi) % (2 * np.pi) - np.pi) * .33
        line = smin(line, np.hypot(u, y - np.clip(y, .868 - l + w, .92)) - w, .045)
    bead = .011 * np.exp(-((line + .024) / .018) ** 2)
    d = smax(core(p) - .015 - bead, line, .024)
    d = smax(d, -(core(p) + .02), .005)
    return smax(d, -(cyl(p, .5, 1.3, .118)), .01)

def rim(p):
    a = arch(p); d = smax(np.abs(a - .024) - .024, np.abs(core(p) - .004) - .024, .014)
    d = np.maximum(d, front(p))
    x, y = p[..., 0], p[..., 1] - DOOR[0]
    ang = np.arctan2(x, y); seg = np.pi / 5
    g = np.where(y > 0, np.abs((ang + seg / 2) % seg - seg / 2) * np.hypot(x, y), np.abs((y + .0) % .045 - .0))
    return smax(d, .0045 - g, .006)

def on_surface(x, y, sgn=1.):
    """Point on the body in front of (x, y)."""
    lo, hi = 0., .6
    for _ in range(30):
        m = (lo + hi) / 2
        if core(V(x, y, sgn * m)[None])[0] < 0: lo = m
        else: hi = m
    return (x, y, sgn * lo)
CRACK = [[(.10, .43), (.135, .46), (.128, .49), (.175, .505), (.20, .54)], [(.128, .49), (.10, .505)], [(.175, .505), (.205, .485), (.222, .492)]]
def gold(p):
    d = np.full(p.shape[:-1], 9., np.float32)
    for line in CRACK:
        pts = [on_surface(*c) for c in line]
        for a, b in zip(pts, pts[1:]): d = np.minimum(d, cap(p, a, b, .0085, .0065))
    return d
def claws(p):
    q = sx(p); d = np.full(p.shape[:-1], 9., np.float32)
    for dx in (-.048, 0, .048): d = np.minimum(d, ell(q, (.135 + dx, .05, .168 - abs(dx) * .35), (.021, .024, .03)))
    return d
def flame(p, c=(0, 1.08, 0), s=1.):
    q = (p - V(*c)) / s; y = q[..., 1]
    r = .098 * np.sqrt(np.clip(y / .07 + .35, 0, 1)) * np.clip(1 - (y / .30), 0, 1) ** .8
    x = q[..., 0] - .035 * np.sin(y * 9) * np.clip(y / .3, 0, 1)
    return (np.hypot(x, q[..., 2]) - r) * .6 * s
def flames(p): return np.minimum(flame(p), flame(p, (0, .385, -.44), .5))

# ---- painted face ------------------------------------------------------
FX, FY = (-.27, .27), (.505, .835)
def face_frame(kind):
    W, H = 1024, 640; s = 2
    im = Image.new("RGBA", (W * s, H * s), (70, 26, 20, 0)); d = ImageDraw.Draw(im)
    X = lambda x: (x - FX[0]) / (FX[1] - FX[0]) * W * s; Y = lambda y: (FY[1] - y) / (FY[1] - FY[0]) * H * s
    E = lambda cx, cy, rx, ry, c: d.ellipse([X(cx - rx), Y(cy + ry), X(cx + rx), Y(cy - ry)], fill=c)
    ink = (62, 22, 20, 255); w = int(X(.0125) - X(0))
    for m in (-1, 1):
        cx, cy = m * .137, .690
        E(m * .212, .588, .036, .021, (255, 112, 84, 255))
        for i in (-1, 0, 1): d.line([X(m * .212 + i * .016 - .004), Y(.581), X(m * .212 + i * .016 + .004), Y(.595)], fill=(214, 66, 52, 255), width=w // 3)
        if kind == "open":
            E(cx, cy, .066, .086, ink); E(cx, cy - .006, .056, .073, (255, 250, 240, 255))
            ix = cx - m * .006
            iris = Image.new("RGBA", im.size); g = ImageDraw.Draw(iris); x0, x1 = X(ix - .049), X(ix + .049); y0, y1 = Y(cy + .064), Y(cy - .076)
            for yy in range(int(y0), int(y1)):
                t = (yy - y0) / (y1 - y0); a, b = np.array([150, 34, 24]), np.array([255, 196, 56]); c = a + (b - a) * min(1, max(0, t * 1.25 - .15))
                g.line([x0, yy, x1, yy], fill=(*c.astype(int), 255))
            mk = Image.new("L", im.size); ImageDraw.Draw(mk).ellipse([x0, y0, x1, y1], fill=255); im.paste(iris, (0, 0), mk); d = ImageDraw.Draw(im)
            E = lambda cx, cy, rx, ry, c: d.ellipse([X(cx - rx), Y(cy + ry), X(cx + rx), Y(cy - ry)], fill=c)
            E(ix, cy + .002, .025, .038, (52, 12, 18, 255))
            E(ix - .020, cy + .034, .019, .023, (255, 255, 255, 255)); E(ix + .021, cy - .038, .010, .012, (255, 244, 214, 255))
            d.arc([X(cx - .072), Y(cy + .092), X(cx + .072), Y(cy - .086)], 200, 340, fill=ink, width=int(w * 1.5))
            for k in (0, 1): d.line([X(cx + m * .060), Y(cy + .045 - k * .02), X(cx + m * (.083 - k * .004)), Y(cy + .062 - k * .028)], fill=ink, width=w)
        elif kind == "blink":
            d.arc([X(cx - .062), Y(cy + .03), X(cx + .062), Y(cy - .045)], 15, 165, fill=ink, width=int(w * 1.2))
        else:
            d.arc([X(cx - .058), Y(cy + .04), X(cx + .058), Y(cy - .075)], 195, 345, fill=ink, width=int(w * 1.4))
        # short clay-dark brow
        d.line([X(cx - .024), Y(.797 + (.002 if m < 0 else .008)), X(cx + .024), Y(.797 + (.008 if m < 0 else .002))], fill=(140, 58, 38, 255), width=int(w * 1.3))
    if kind == "happy":
        d.pieslice([X(-.040), Y(.640), X(.040), Y(.545)], 0, 180, fill=ink); d.pieslice([X(-.030), Y(.633), X(.030), Y(.556)], 0, 180, fill=(196, 48, 44, 255))
        E(0, .567, .017, .010, (255, 134, 108, 255)); d.polygon([X(.010), Y(.592), X(.026), Y(.592), X(.018), Y(.577)], fill=(255, 252, 240, 255))
    else:
        for m in (-1, 1): d.arc([X(m * .0195 - .020), Y(.622), X(m * .0195 + .020), Y(.585)], 5, 175, fill=ink, width=int(w * .8))
        d.polygon([X(.016), Y(.588), X(.032), Y(.590), X(.026), Y(.571)], fill=(255, 252, 240, 255), outline=ink)
    return im.resize((W, H), Image.LANCZOS)
def patch(f, x, y, nx, ny, off, depth=0.):
    gx, gy = np.meshgrid(np.linspace(*x, nx), np.linspace(*y, ny)); X = np.stack([gx, gy], -1).reshape(-1, 2).astype(np.float32)
    lo, hi = np.zeros(len(X), np.float32), np.full(len(X), .6, np.float32)
    for _ in range(26):
        m = (lo + hi) / 2; ins = f(np.column_stack([X, m])) < 0; lo, hi = np.where(ins, m, lo), np.where(ins, hi, m)
    v = np.column_stack([X, lo]).astype(np.float32); e = .003
    nr = np.stack([f(v + V(*(e * (np.arange(3) == i)))) - f(v - V(*(e * (np.arange(3) == i)))) for i in range(3)], -1); nr /= np.maximum(L(nr)[:, None], 1e-9)
    uv = np.column_stack([(X[:, 0] - x[0]) / (x[1] - x[0]), (y[1] - X[:, 1]) / (y[1] - y[0])]).astype(np.float32)
    i = (np.arange(ny - 1)[:, None] * nx + np.arange(nx - 1)).ravel()
    t = np.concatenate([np.stack([i, i + 1, i + nx + 1], 1), np.stack([i, i + nx + 1, i + nx], 1)])
    return v + nr * off - V(0, 0, depth), nr, t, uv

# ---- skeleton ----------------------------------------------------------
BONES = [("root", None, (0, 0, 0)), ("body", 0, (0, .16, 0)), ("head", 1, (0, .50, 0)), ("arm_l", 1, (.225, .425, .06)), ("arm_r", 1, (-.225, .425, .06)),
         ("leg_l", 0, (.13, .20, 0)), ("leg_r", 0, (-.13, .20, 0)), ("tail_1", 1, (0, .22, -.2)), ("tail_2", 7, TAIL[2]), ("ear_l", 2, (.30, .77, 0)), ("ear_r", 2, (-.30, .77, 0))]
def weights(v):
    W = np.zeros((len(v), len(BONES)), np.float32); s = lambda a, b, x: (lambda t: t * t * (3 - 2 * t))(np.clip((x - a) / (b - a), 0, 1))
    soft = lambda d, k: np.clip(.5 + d / k, 0, 1)
    c = core(v); rest = np.ones(len(v), np.float32)
    left = s(-.02, .02, v[:, 0])
    def take(names, amt):
        nonlocal rest
        a = rest * amt; W[:, names[0]] += a * left; W[:, names[1]] += a * (1 - left); rest = rest - a
    take((3, 4), soft(c - arms(v) - .02, .07) * (v[:, 1] < .56))
    take((5, 6), soft(c - legs(v) - .02, .08) * (v[:, 1] < .3))
    take((9, 10), soft(c - ears(v) - .01, .04) * (v[:, 1] > .6))
    t = soft(np.minimum(c, .3) - tail(v) - .03, .09) * (v[:, 2] < -.1) * (v[:, 1] < .75); up = s(.21, .30, v[:, 1]) * (v[:, 2] < -.33)
    W[:, 7] += rest * t * (1 - up); W[:, 8] += rest * t * up; rest = rest * (1 - t)
    h = s(.42, .60, v[:, 1]); W[:, 2] += rest * h; W[:, 1] += rest * (1 - h)
    o = np.argsort(-W, 1)[:, :4]; w = np.take_along_axis(W, o, 1); w /= w.sum(1, keepdims=True)
    return o.astype(np.uint8), w.astype(np.float32)

def main():
    box = ((-.52, -.04, -.56), (.52, 1.16, .40)); parts = {}
    parts["clay"] = mesh(clay, *box, .0115)
    parts["glaze"] = mesh(glaze, (-.42, .5, -.40), (.42, 1.06, .40), .0085)
    parts["brick"] = mesh(rim, (-.18, .18, .1), (.18, .48, .34), .005)
    parts["gold"] = mesh(gold, (.06, .40, .05), (.27, .58, .36), .0045)
    parts["claws"] = mesh(claws, (-.24, 0, .1), (.24, .1, .22), .0055)
    parts["flame"] = mesh(flames, (-.16, .3, -.54), (.16, 1.42, .16), .0095)
    v = parts["flame"][0]; back = v[:, 2] < -.25      # height above each flame's foot, so it flickers from there
    parts["flame"] += (np.column_stack([v[:, 0], np.where(back, (v[:, 1] - .385) * 2, v[:, 1] - 1.08)]).astype(np.float32),)
    parts["face"] = patch(core, FX, FY, 40, 26, .0035)
    parts["fire"] = patch(core, (-.10, .10), (.215, .415), 12, 12, 0, .062)
    sheet = Image.new("RGBA", (1024, 1920))
    for i, k in enumerate(("open", "blink", "happy")): sheet.paste(face_frame(k), (0, 640 * i))
    write_glb(OUT, "Kilnip", parts, BONES, lambda _, v: weights(v))
    sheet.save(OUT.with_name("kilnip_face.png"))
main()

"""Sculpts the monsters of the drowned seaside town into godot/showcase/<name>.glb with a face sheet each:
Beakerbill, Bellopus, Barbotter, Boilpup, Parcoil and Flukejaw.
Usage: python tools/sculpt/seaside.py [name ...]      (needs numpy, pillow and fast-simplification)
"""
from newcomers import *
from eyes import styled
from PIL import Image, ImageDraw

FAR = lambda p: np.full(p.shape[:-1], 9., np.float32)
def block(p, c, h, r): q = np.abs(p - V(*c)) - V(*h) + r; return np.minimum(q.max(-1), 0) + L(np.maximum(q, 0)) - r
def tilt(p, c, rx=0., rz=0.):
    """Turns the space round a point: rx leans forward and back, rz sideways. Shapes are then written round (0, 0, 0)."""
    q = p - V(*c); y, z = turn(q[..., 1], q[..., 2], rx); x, y = turn(q[..., 0], y, rz); return np.stack([x, y, z], -1)
def union(p, *fs):
    d = fs[0](p)
    for f in fs[1:]: d = np.minimum(d, f(p))
    return d
def paint(f, region, t=.006): return lambda p: np.maximum(np.abs(f(p)) - t, region(p))     # a coloured patch on the surface of f

def chained(p, pts, w=.0125, r=.030):
    """Chain links that follow the points; every second link is turned a quarter."""
    d = FAR(p); n = len(pts)
    for i, c in enumerate(pts):
        f = V(*pts[(i + 1) % n]) - V(*pts[i - 1]) if 0 < i < n - 1 else (V(*pts[1]) - V(*pts[0]) if i == 0 else V(*pts[-1]) - V(*pts[-2])); f = f / np.linalg.norm(f); o = V(0, 0, 1) if i % 2 else np.cross(f, V(0, 0, 1)); o = o - f * (o @ f); o /= np.linalg.norm(o)
        q = p - V(*c); u, v = q @ f, q @ o; k = q @ np.cross(f, o); d = np.minimum(d, np.hypot(np.hypot(np.maximum(np.abs(u) - .020, 0), v) - r * .72, k) - w)
    return d

def caret_sheet(x, y, s):
    """A face sheet for eyes that are always shut in a smile: ^^. s: caret (cx, cy, half width, height), and the rest as in face.sheet."""
    cx, cy, rx, h = s["caret"]; im = sheet(x, y, {**s, "eye": (9., 9., .01, .01), "iris": ((0, 0, 0), (0, 0, 0))}); W, H = im.width, im.height // 3; u = 3 * W / (x[1] - x[0]); out = Image.new("RGBA", im.size)
    for i, (tall, wide) in enumerate(((1., 1.), (.45, 1.05), (1.25, 1.))):          # at rest, blinking or asleep, happy
        f = Image.new("RGBA", (W * 3, H * 3), (*s["ink"], 0)); f.paste(im.crop((0, H * i, W, H * i + H)).resize(f.size)); d = ImageDraw.Draw(f); r = .0085 * u
        for m in (-1, 1):
            q = [((m * cx + a * rx * wide - x[0]) * u, (y[1] - cy - (b - .5) * h * tall) * u) for a, b in ((-1, 0), (-.12, .93), (0, 1), (.12, .93), (1, 0))]; d.line(q, fill=s["ink"], width=int(r * 2), joint="curve")
            for a, b in q: d.ellipse([a - r, b - r, a + r, b + r], fill=s["ink"])
        out.paste(f.resize((W, H), Image.LANCZOS), (0, H * i))
    return out
def make(name, bones, parts, face=None, keep=.45, warp=None):
    """parts: name -> (shape, low corner, high corner, step, bone). The bone is a name, a name ending in _ (left or right by side),
    or a function that takes the points and returns {bone: weight}. warp moves the finished points (and the bones), for another build of the same body."""
    names = [b[0] for b in bones]; made, bind = {}, {}
    for k, (f, lo, hi, h, bone) in parts.items(): made[k] = f if isinstance(f, tuple) else thin(f, mesh(f, lo, hi, h), keep); bind[k] = bone
    if face: head, x, y, look, bone, off = face; made["face"] = patch(head, x, y, 44, 30, off, look.get("depth", (0, .7))); bind["face"] = bone
    def weights(part, v):
        W = np.zeros((len(v), len(bones)), np.float32); b = bind[part]
        if callable(b): b = b(v)
        elif b.endswith("_"): l = ss(-.02, .02, v[:, 0]); b = {b + "l": l, b + "r": 1 - l}
        else: b = {b: 1.}
        for bone, w in b.items(): W[:, names.index(bone)] += w
        o = np.argsort(-W, 1)[:, :4]; w = np.take_along_axis(W, o, 1); return o.astype(np.uint8), (w / np.maximum(w.sum(1, keepdims=True), 1e-6)).astype(np.float32)
    if warp:
        W_ = {k: weights(k, m[0]) for k, m in made.items()}; weights = lambda part, v: W_[part]
        made = {k: (warp(m[0], k), *m[1:]) for k, m in made.items()}; bones = [(n, i, tuple(map(float, warp(V(*c)[None], n)[0]))) for n, i, c in bones]
    write_glb(OUT / f"{name}.glb", name.capitalize(), made, bones, weights)
    if face: (caret_sheet if "caret" in look else sheet)(x, y, styled(name, look)).save(OUT / f"{name}_face.png")
def rise(lo, hi, low="body", high="head"): return lambda v: (lambda h: {low: 1 - h, high: h})(ss(lo, hi, v[:, 1]))

# ---- Beakerbill: a mad scientist of a pelican, brewing in its own beak --
def beakerbill():
    head = lambda p: ell(p, (0, 1.02, .10), (.215, .195, .200))
    def body(p):
        d = smin(ell(p, (0, .47, -.06), (.250, .230, .310)), cap(p, (0, .50, -.28), (0, .56, -.44), .110, .035), .08)
        d = smin(d, cap(p, (0, .56, .06), (0, .92, .08), .150, .110), .08); return smin(d, head(p), .06)
    def wings(p):
        q = sx(p); y, z = turn(q[..., 1] - .51, q[..., 2] + .08, -.30); return smax(ell(np.stack([q[..., 0], y, z], -1), (.215, 0, -.02), (.085, .160, .270)) - .006 * np.sin(z * 30 + y * 9), .12 - q[..., 0], .02)
    def gloves(p):                                 # long rubber gloves over the wing tips
        q = sx(p); d = FAR(p)
        for i, (y, z, l) in enumerate(((.46, -.32, .19), (.40, -.29, .17), (.52, -.33, .16))): d = np.minimum(d, ell(np.stack([q[..., 0], *turn(q[..., 1] - y, q[..., 2] - z, -.34)], -1), (.205 + .012 * i, 0, -.05), (.030, .042, l)))
        y, z = turn(q[..., 1] - .465, q[..., 2] + .265, -.34); return smin(d, np.hypot(np.hypot((q[..., 0] - .215) * 1.5, y) - .098, z) - .024, .015)
    def legs(p):
        q = sx(p); d = cap(q, (.105, .28, -.02), (.110, .05, .0), .026, .022); x, z = turn(q[..., 0] - .112, q[..., 2], .22); k = np.clip((z + .05) / .22, 0, 1)
        return smin(d, smax(np.maximum(np.abs(x) - .025 - .085 * k, np.abs(z - .06) - .105 - .016 * np.abs(np.cos(x * 34))), np.abs(q[..., 1] - .022) - .020 + .008 * np.abs(np.cos(x * 34)), .012), .02)
    # lab coat: open at the front, flared at the hem, with a turned collar
    def coat(p):
        y = p[..., 1]; a = np.arctan2(p[..., 0], p[..., 2] - .02); flare = .10 * np.clip(.42 - y, 0, .3) * (1 + .5 * np.sin(a * 9)); d = np.abs(np.minimum(body(p), np.hypot(p[..., 0], (p[..., 2] + .06) * .82) - .235 + 9 * (y > .44)) - .020 - flare) - .012
        return smax(smax(d, np.maximum(y - .705 - .25 * np.clip(-p[..., 2], 0, .1), .215 + .015 * np.sin(a * 5) - y), .010), np.where(p[..., 2] > 0, .030 + .16 * np.clip(y - .50, 0, 1) + .08 * np.clip(.42 - y, 0, 1) - np.abs(p[..., 0]), -9.), .008)
    def lapel(p): x, y = np.abs(p[..., 0]), p[..., 1]; return np.maximum(np.maximum(np.abs(body(p) - .042) - .010, np.maximum(np.abs(x - .070 - .20 * np.clip(y - .52, 0, 1)) - .042 + .10 * np.abs(y - .62), np.abs(y - .605) - .100)), .0 - p[..., 2])
    collar = lambda p: smax(np.abs(np.hypot(p[..., 0], p[..., 2] - .055) - .168 - .25 * np.clip(p[..., 1] - .68, 0, 1)) - .011, np.maximum(np.abs(p[..., 1] - .715) - .055, p[..., 2] - .10), .008)
    front = lambda x, y, off: next(z for z in np.linspace(.45, 0, 400) if body(V(x, y, z)[None])[0] < off)
    buttons = lambda p: union(p, *[lambda q, y=y: ell(q, (.062, y, front(.062, y, .036)), (.015, .015, .010)) for y in (.47, .40, .33)])
    X = [(.128, .0), (.158, .012), (.188, -.004)]; TZ = front(.16, .52, .045)
    tubes = [lambda p, i=i: cap(p, (X[i][0], .470, TZ - .010 - .03 * i), (X[i][0], .600 + X[i][1], TZ + .012 - .03 * i), .0135) for i in range(3)]
    pocket = lambda p: np.maximum(np.abs(body(p) - .046) - .013, np.maximum(np.maximum(np.abs(p[..., 0] - .158) - .058, np.abs(p[..., 1] - .475) - .042), -p[..., 2]))
    # the beak: a long flat bill and a flask where a pelican has its pouch
    wide = lambda z: np.interp(z, [.20, .34, .60, .80, .90], [.120, .104, .088, .086, .074]).astype(np.float32)
    plan = lambda p, off=0.: smax(np.abs(p[..., 0]) - wide(p[..., 2]) - off, np.where(p[..., 2] > .82, np.hypot(p[..., 0], p[..., 2] - .82) - .082 - off, .20 - p[..., 2]), .012)
    bill = lambda p: smax(plan(p, .008), np.maximum(.944 - p[..., 1], p[..., 1] - 1.034 + .052 * np.clip((p[..., 2] - .24) / .5, 0, 1) + 2.2 * p[..., 0] ** 2), .016)
    nares = lambda p: cap(sx(p), (.040, 1.004, .330), (.036, .990, .395), .0075)
    rim = lambda p: smax(np.abs(plan(p) + .016) - .012, np.abs(p[..., 1] - .925) - .017, .008)
    O = V(0, .790, .520); flask = lambda p: smax(ell(p, O, (.150, .185, .270)), p[..., 1] - .925, .01)
    level = lambda p: p[..., 1] - .815 - .008 * np.sin(p[..., 0] * 30 + p[..., 2] * 22); brew = lambda p: smax(flask(p) + .015, level(p), .008)
    marks = lambda p: np.maximum(np.abs(flask(p) - .002) - .005, np.maximum(np.minimum(*[np.maximum(np.abs(p[..., 1] - y) - .0055, np.abs(p[..., 0] - .02 + w) - w) for y, w in ((.700, .030), (.745, .045))]), -p[..., 2] + .5))
    bub = [(.045, .72, .62, .022), (-.05, .69, .58, .016), (-.02, .77, .70, .013), (.075, .765, .54, .015), (-.08, .75, .50, .019), (.02, .66, .52, .012), (-.03, .832, .64, .024), (.045, .838, .56, .018), (.0, .838, .43, .021)]
    bubbles = lambda p: union(p, *[lambda q, b=b: L(q - V(*b[:3])) - b[3] for b in bub])
    B = [("root", None, (0, 0, 0)), ("body", 0, (0, .30, 0)), ("head", 1, (0, .84, .06)), ("jaw", 2, (0, .925, .26)), ("arm_l", 1, (.18, .60, .08)), ("arm_r", 1, (-.18, .60, .08)), ("leg_l", 0, (.105, .28, -.02)), ("leg_r", 0, (-.105, .28, -.02)), ("bubble", 3, (0, .72, .58))]
    J = ((-.17, .59, .23), (.17, .94, .81)); K = ((-.36, .18, -.52), (.36, .80, .34))
    P = {"feather": (body, (-.30, .20, -.52), (.30, 1.24, .34), .010, rise(.66, .92)), "wing": (wings, (-.32, .28, -.44), (.32, .72, .26), .0085, "arm_"), "glove": (gloves, (-.33, .16, -.58), (.33, .62, -.10), .0070, "arm_"), "leg": (legs, (-.26, -.005, -.09), (.26, .32, .22), .0065, "leg_"),
         "coat": (coat, *K, .0075, "body"), "lapel": (lapel, (-.25, .48, .0), (.25, .73, .34), .0058, "body"), "collar": (collar, (-.24, .64, -.16), (.24, .79, .13), .0060, "body"), "button": (buttons, (.03, .30, .10), (.09, .50, .38), .0042, "body"), "pocket": (pocket, (.09, .42, .0), (.23, .53, .30), .0050, "body"), "tube_a": (tubes[0], (.10, .44, .0), (.22, .64, .35), .0042, "body"), "tube_b": (tubes[1], (.10, .44, .0), (.22, .64, .35), .0042, "body"), "tube_c": (tubes[2], (.10, .44, .0), (.22, .64, .35), .0042, "body"),
         "bill": (bill, (-.14, .88, .18), (.14, 1.05, .93), .0058, "head"), "nares": (nares, (-.06, .97, .31), (.06, 1.02, .41), .0040, "head"), "rim": (rim, (-.14, .895, .18), (.14, .955, .92), .0052, "jaw"), "flask": (flask, *J, .0085, "jaw"), "brew": (brew, *J, .0085, "jaw"), "mark": (marks, *J, .0045, "jaw"), "bubble": (bubbles, (-.14, .61, .50), (.14, .87, .70), .0050, "bubble")}
    look = dict(eye=(.110, 1.066, .062, .068), iris=((214, 92, 20), (255, 226, 90)), ink=(34, 36, 60), lid=((136, 146, 190, 255), .30), tilt=-.010, bag=(112, 86, 150), brow=((44, 48, 84), 1.166, -.012, .016), mouth=(1., "none"), depth=(.10, .40))
    make("beakerbill", B, P, (head, (-.198, .198), (.985, 1.190), look, "head", .004))

# ---- Bellopus: an octopus that never gave the diving helmet back --------
def bellopus():
    O = V(0, .74, 0); R = .345; WY = .725; rot = lambda b: V(np.sin(b), 0, np.cos(b))
    head = lambda p: ell(p, (0, .720, .015), (.285, .270, .275))
    front = lambda p: np.hypot(p[..., 0], p[..., 1] - WY)                  # distance from the axis of the front window
    def side(p): return np.hypot(p[..., 1] - .76, p[..., 2] + .02)
    def helmet(p):
        d = np.abs(ell(p, O, (R, R * .97, R)) + .010) - .014; d = smax(d, .455 - p[..., 1], .01)
        d = np.maximum(d, -np.maximum(front(p) - .228, -p[..., 2])); return np.maximum(d, -np.maximum(side(p) - .078, .2 - np.abs(p[..., 0])))
    def brass(p):                                  # window frames, collar and the valve on top
        d = np.maximum(np.abs(front(p) - .236) - .030, np.abs(p[..., 2] - .262) - .036) - .006
        d = np.minimum(d, np.maximum(np.abs(side(p) - .086) - .020, np.abs(np.abs(p[..., 0]) - .328) - .030) - .004)
        d = np.minimum(d, ring(p, .462, .272, .034)); d = np.minimum(d, cyl(p, 1.055, 1.115, .062)); return np.minimum(d, np.minimum(cyl(p, 1.11, 1.135, .082, .010), L(p - V(0, 1.150, 0)) - .026))
    plate = lambda p: (lambda r: smax(np.abs(p[..., 1] - .405 + .55 * np.clip(r - .20, 0, 1)) - .020, r - .335 - .012 * np.cos(np.arctan2(p[..., 0], p[..., 2]) * 4), .012))(np.hypot(p[..., 0], p[..., 2]))
    def bolts(p):
        d = FAR(p)
        for a in np.arange(8) * np.pi / 4 + .39: d = np.minimum(d, L(p - V(.236 * np.sin(a), WY + .236 * np.cos(a), .302)) - .017)
        for a in np.arange(8) * np.pi / 4: d = np.minimum(d, L(p - rot(a) * .292 - V(0, .378, 0)) - .021)
        return d
    bars = lambda p: np.maximum(np.minimum(np.abs(p[..., 2]) - .009, np.abs(p[..., 1] - .76) - .009), np.maximum(side(p) - .080, np.abs(np.abs(p[..., 0]) - .338) - .009))
    pane = lambda p: smax(ell(p, (0, .725, .10), (.262, .262, .245)), np.maximum(front(p) - .226, .22 - p[..., 2]), .004)
    patina = paint(lambda p: np.minimum(helmet(p), brass(p)), lambda p: np.minimum(np.minimum(L(p - V(-.20, .98, .12)) - .125, L(p - V(.27, .56, -.16)) - .13), np.minimum(L(p - V(.10, 1.07, -.10)) - .075, L(p - V(-.30, .55, .06)) - .085)) + .022 * np.sin(p[..., 0] * 43 + 1) * np.sin(p[..., 1] * 47) + .016 * np.sin(p[..., 2] * 61 + p[..., 0] * 30))
    Q_ = [(0, .97, -.22), (.01, 1.08, -.27), (.02, 1.15, -.24), (.070, 1.215, -.23), (.120, 1.29, -.23), (.085, 1.375, -.23), (-.02, 1.405, -.23), (-.115, 1.360, -.23), (-.130, 1.290, -.23)]
    hose = lambda p: rope(p, Q_, [.040, .036, .034, .038, .042, .042, .040, .038, .042], .01, 6) - .006 * np.sin(p[..., 1] * 120 + p[..., 0] * 110)      # the air hose asks a question
    nozzle = lambda p: np.minimum(np.maximum(np.hypot(p[..., 0] + .132, p[..., 2] + .23) - .054, np.abs(p[..., 1] - 1.275) - .026), L((p - V(0, .97, -.22)) * V(1, 1.4, 1)) - .062)
    # eight arms; every one reaches out and curls in its own way
    A = np.arange(8) * np.pi / 4 + np.pi / 8; curls = [(.92, .20, 1), (1.05, .10, 1), (.98, .15, -1), (1.08, .08, 1), (.98, .12, -1), (1.06, .10, 1), (1.04, .16, 1), (.94, .24, -1)]
    def arm(i):
        a = A[i]; far, lift, s = curls[i]; o, t = rot(a), rot(a + np.pi / 2) * s; u = V(0, 1, 0)
        return [o * .13 + u * .40, o * .25 + u * .27, o * .37 * far + u * .105, o * .50 * far + u * .055, o * .61 * far + t * .035 + u * (.065 + lift * .3), o * .64 * far + t * .105 + u * (.085 + lift * .6), o * .575 * far + t * .145 + u * (.09 + lift * .75), o * .535 * far + t * .100 + u * (.09 + lift * .62)]
    AR = [.088, .078, .066, .055, .044, .035, .027, .018]
    def arms(p):
        d = ell(p, (0, .40, 0), (.215, .090, .215)); 
        for i in range(8): d = smin(d, rope(p, arm(i), AR, .02, 4), .035)
        return smax(d, .003 - p[..., 1], .01)
    def cups(p):                                   # suckers along the side each arm turns towards you
        d = FAR(p)
        for i in range(8):
            q = np.array(smooth(arm(i), 3)); r = np.interp(np.linspace(0, 1, len(q)), np.linspace(0, 1, 8), AR); s = curls[i][2]
            for j in range(5, len(q) - 3, 2):
                f = q[j + 1] - q[j - 1]; f /= np.linalg.norm(f); n = np.cross(f, V(0, 1, 0)) * s * -1; n /= max(np.linalg.norm(n), 1e-6); d = np.minimum(d, L(p - V(*(q[j] + n * r[j] * .80 + V(0, r[j] * .25, 0)))) - r[j] * .42)
        return d
    def reach(v):                                  # each arm follows its own two bones
        a = np.arctan2(v[:, 0], v[:, 2]); r = np.hypot(v[:, 0], v[:, 2]); out = {"body": 1 - ss(.14, .24, r)}; k = np.argmin(np.abs((a[:, None] - A + np.pi) % (2 * np.pi) - np.pi), 1); g, e = ss(.14, .24, r), ss(.36, .50, r)
        for i in range(8): out[f"tent_{i}"] = (k == i) * g * (1 - e); out[f"tip_{i}"] = (k == i) * g * e
        return out
    B = [("root", None, (0, 0, 0)), ("body", 0, (0, .36, 0)), ("head", 1, (0, .46, 0))]
    for i in range(8): B.append((f"tent_{i}", 1, tuple(map(float, rot(A[i]) * .17 + V(0, .33, 0))))); B.append((f"tip_{i}", len(B) - 1, tuple(map(float, rot(A[i]) * .42 + V(0, .08, 0)))))
    B.append(("hose", 2, (0, .97, -.22)))
    H = ((-.38, .42, -.38), (.38, 1.20, .38)); T = ((-.78, -.005, -.78), (.78, .52, .78))
    P = {"skin": (head, (-.30, .43, -.28), (.30, 1.0, .31), .012, "head"), "arms": (arms, *T, .0110, reach), "cups": (cups, *T, .0085, reach), "helmet": (helmet, *H, .0090, "head"), "brass": (brass, *H, .0080, "head"), "plate": (plate, (-.37, .28, -.37), (.37, .45, .37), .0085, "body"),
         "bolt": (bolts, (-.33, .34, -.33), (.33, 1.0, .34), .0060, rise(.42, .44)), "bars": (bars, (-.36, .66, -.12), (.36, .86, .08), .0052, "head"), "patina": (patina, *H, .0080, "head"), "hose": (hose, (-.22, .92, -.34), (.22, 1.64, -.14), .0070, "hose"), "nozzle": (nozzle, (-.22, .88, -.31), (.08, 1.46, -.14), .0060, "hose"), "pane": (pane, (-.24, .48, .20), (.24, .97, .36), .0080, "head")}
    look = dict(eye=(.098, .748, .062, .066), ink=(84, 24, 56), brow=((84, 24, 56), .838, -.020, .013), cheek=(.168, .660, (255, 120, 130)), mouth=(.640, "wobble"), grin=.034)
    make("bellopus", B, P, (head, (-.205, .205), (.575, .885), look, "head", .004))

# ---- Barbotter: an otter that lives in a beach grill --------------------
def barbotter():
    head = lambda p: smin(ell(p, (0, 1.00, .03), (.245, .200, .210)), ell(sx(p), (.115, .935, .09), (.120, .085, .110)), .05)
    def fur(p):
        d = smin(head(p), cap(p, (0, .52, .0), (0, .84, .0), .185, .135), .07)
        for m in (-1, 1): d = smin(d, L((p - V(m * .205, 1.135, -.01)) * V(1, 1, 1.3)) - .052, .02)
        return d
    AL, AR_ = [(.13, .77, .04), (.27, .70, .12), (.275, .665, .27)], [(-.13, .77, .04), (-.30, .76, .13), (-.325, .87, .24)]
    arms = lambda p: np.minimum(chain(p, AL, [.066, .062, .062], .03), chain(p, AR_, [.066, .062, .064], .03))
    feet = lambda p: smin(cap(sx(p), (.115, .24, .02), (.125, .07, .05), .066, .062), smax(ell(sx(p), (.130, .045, .115), (.082, .046, .120)), .003 - p[..., 1], .01), .03)
    tail = lambda p: smax(chain(p, [(0, .30, -.20), (0, .17, -.36), (0, .075, -.52), (0, .055, -.72)], [.085, .080, .066, .030], .03), .003 - p[..., 1], .01)
    muzzle = lambda p: np.minimum(smin(ell(sx(p), (.045, .925, .215), (.066, .050, .052)), ell(p, (0, .895, .190), (.060, .036, .050)), .02), 9.)
    bib = paint(fur, lambda p: np.maximum(np.abs(p[..., 0]) - .115, np.maximum(p[..., 1] - .84, .04 - p[..., 2])))
    inner = lambda p: L((sx(p) - V(.207, 1.138, .022)) * V(1, 1, 1.2)) - .034
    nose = lambda p: smin(ell(p, (0, .965, .258), (.036, .022, .020)), ell(p, (0, .948, .258), (.016, .016, .016)), .01)
    whisk = lambda p: np.minimum(*[cap(sx(p), (.085, .925 + .012 * i, .235), (.205, .925 + .045 * i, .215), .0050, .0020) for i in (-1, 1)])
    def smile(p): return np.maximum(np.minimum(np.abs(np.hypot(np.abs(p[..., 0]) - .024, p[..., 1] - .922) - .024) + 9 * (p[..., 1] > .920), np.maximum(np.abs(p[..., 0]), np.abs(p[..., 1] - .932) - .012)) - .0042, np.abs(muzzle(p)) - .006 + 9 * (p[..., 2] < .15))
    # the grill: a kettle bowl round the waist, a grate, coals and the lid for a hat
    K = V(0, .565, 0); r2 = lambda p: np.hypot(p[..., 0], p[..., 2])
    def bowl(p): d = np.abs(ell(p, K, (.350, .335, .350)) + .010) - .014; return smax(d, p[..., 1] - .565, .008)
    rim = lambda p: np.minimum(ring(p, .568, .345, .020), ring(p, .30, .235, .012))
    def grate(p):
        bars_ = np.minimum(np.abs((p[..., 0] / .062) % 1 - .5) * .062 - .008, 9.); d = np.maximum(np.hypot(np.minimum(bars_ + .008, 9.), p[..., 1] - .572) - .0085, r2(p) - .335); return np.maximum(d, .15 - r2(p))
    def coals(p):
        d = FAR(p)
        for i in range(26): a, r = i * 2.4, .20 + .095 * ((i * .618) % 1); d = np.minimum(d, block(tilt(p, (r * np.sin(a), .520 + .010 * np.sin(i * 5), r * np.cos(a)), i * 1.3, i * .7), (0, 0, 0), (.036, .028, .032), .013))
        return d
    ash = lambda p: np.maximum(r2(p) - .325, np.abs(p[..., 1] - .500) - .012)
    vents = lambda p: np.maximum(np.abs(ell(p, K, (.350, .335, .350)) - .002) - .006, np.minimum(np.minimum(np.hypot(p[..., 0] + .075, p[..., 1] - .405), np.hypot(p[..., 0], p[..., 1] - .405)), np.hypot(p[..., 0] - .075, p[..., 1] - .405)) - .022 + 9 * (p[..., 2] < 0))
    hq = lambda p: tilt(p, (.045, 1.150, -.005), -.10, .22)
    def lid(p): q = hq(p); d = np.abs(ell(q, (0, 0, 0), (.255, .160, .255)) + .010) - .014; return smax(d, -q[..., 1], .008)
    def lidrim(p): q = hq(p); return np.minimum(ring(q, .004, .250, .017), np.minimum(cap(q, (-.055, .150, 0), (-.055, .205, 0), .010), cap(q, (.055, .150, 0), (.055, .205, 0), .010)))
    def knob(p): q = hq(p); return cap(q, (-.075, .212, 0), (.075, .212, 0), .024)
    # a skewer to share
    S0, S1 = V(-.300, .74, .27), V(-.385, 1.33, .31); at = lambda t: S0 + (S1 - S0) * t; sq = lambda p, t: tilt(p, at(t), .06, -.143)
    stick = lambda p: cap(p, S0, S1, .0095, .005)
    shrimp = lambda p: block(sq(p, .60), (0, 0, 0), (.052, .036, .048), .022)
    pepper = lambda p: smin(block(sq(p, .46), (0, 0, 0), (.056, .026, .052), .018), block(sq(p, .74), (0, 0, 0), (.050, .024, .046), .018), .001)
    corn = lambda p: ell(sq(p, .87), (0, 0, 0), (.040, .044, .040))
    B = [("root", None, (0, 0, 0)), ("body", 0, (0, .34, 0)), ("head", 1, (0, .84, 0)), ("arm_l", 1, (.14, .77, .04)), ("arm_r", 1, (-.14, .77, .04)), ("leg_l", 0, (.115, .26, .02)), ("leg_r", 0, (-.115, .26, .02)), ("tail_1", 1, (0, .30, -.20)), ("lid", 2, (.045, 1.15, -.18))]
    G = ((-.38, .20, -.38), (.38, .60, .38)); LB = ((-.26, 1.06, -.30), (.35, 1.46, .28)); K1 = ((-.47, .72, .20), (-.24, 1.36, .39))
    P = {"fur": (fur, (-.28, .34, -.20), (.28, 1.22, .26), .0095, rise(.78, .90)), "arm": (arms, (-.41, .58, -.05), (.36, .95, .35), .0085, "arm_"), "foot": (feet, (-.23, -.005, -.07), (.23, .33, .25), .0080, "leg_"), "tail": (tail, (-.11, -.005, -.78), (.11, .42, -.10), .0085, "tail_1"),
         "muzzle": (muzzle, (-.13, .84, .12), (.13, .99, .28), .0060, "head"), "bib": (bib, (-.13, .50, .0), (.13, .87, .22), .0065, "body"), "inner": (inner, (-.26, 1.08, -.03), (.26, 1.19, .07), .0055, "head"), "nose": (nose, (-.045, .92, .225), (.045, 1.0, .29), .0040, "head"), "smile": (smile, (-.06, .885, .16), (.06, .955, .29), .0032, "head"), "whisker": (whisk, (-.22, .87, .20), (.22, .98, .25), .0035, "head"),
         "bowl": (bowl, *G, .0090, "body"), "steel": (rim, (-.38, .27, -.38), (.38, .60, .38), .0065, "body"), "grate": (grate, (-.35, .555, -.35), (.35, .59, .35), .0052, "body"), "coal": (coals, (-.35, .45, -.35), (.35, .60, .35), .0070, "body"), "ember": (ash, (-.34, .48, -.34), (.34, .52, .34), .0080, "body"), "vent": (vents, (-.11, .37, .24), (.11, .44, .37), .0045, "body"),
         "lid": (lid, *LB, .0085, "lid"), "lidrim": (lidrim, *LB, .0060, "lid"), "knob": (knob, *LB, .0060, "lid"), "stick": (stick, *K1, .0045, "arm_r"), "shrimp": (shrimp, *K1, .0055, "arm_r"), "pepper": (pepper, *K1, .0055, "arm_r"), "corn": (corn, *K1, .0055, "arm_r")}
    look = dict(caret=(.112, 1.006, .050, .048), ink=(52, 30, 30), cheek=(.178, .945, (255, 140, 120)), mouth=(.900, "none"))      # his eyes are always like this: ^^
    make("barbotter", B, P, (head, (-.222, .222), (.885, 1.125), look, "head", .004))

# ---- Boilpup: a seal pup that grew into a paddle steamer ----------------
def boilpup():
    def head(p):                                   # flat brow, long snout, heavy jowls and tufted cheeks
        d = smin(ell(p, (0, .865, .185), (.205, .170, .235)), cap(p, (0, .825, .33), (0, .785, .485), .125, .088), .07); q = sx(p)
        d = smin(d, ell(q, (.078, .752, .425), (.080, .062, .088)), .04); d = smin(d, cap(q, (.165, .815, .13), (.290, .735, .015), .070, .006), .05); return smin(d, cap(q, (.150, .745, .13), (.245, .640, .035), .055, .006), .04)
    crest = lambda p: np.minimum(np.minimum(cap(p, (0, 1.005, .20), (0, 1.115, .035), .050, .005), cap(p, (0, .985, .08), (0, 1.045, -.105), .050, .005)), cap(p, (0, .930, .0), (0, .945, -.170), .045, .005))
    trunk = lambda p: chain(p, [(0, .72, .13), (0, .48, .13), (0, .295, .03), (0, .255, -.24), (0, .165, -.58)], [.150, .200, .260, .235, .105], .10)
    def flip(p):                                   # front flippers, set like the feet of a figurehead
        q = sx(p) - V(.175, .235, .23); x, y = turn(q[..., 0], q[..., 1], -.80); x, z = turn(x, q[..., 2], .55); k = np.clip(x / .32, 0, 1); return smax(np.maximum(np.abs(z) - .070 - .040 * k - .010 * np.cos(z * 70) * (k > .9), np.abs(x - .14) - .175), np.abs(y) - .042 + .020 * k, .030)
    def hind(p):
        q = sx(p) - V(.030, .130, -.63); x, z = turn(q[..., 0], q[..., 2], .55); k = np.clip(-z / .28, 0, 1); return smax(np.maximum(np.abs(x) - .036 - .075 * k, np.abs(z + .12) - .165 - .018 * np.cos(x * 60)), np.abs(q[..., 1] - .10 * k * k) - .030 + .012 * k, .022)
    whole = lambda p: smin(smin(trunk(p), head(p), .06), crest(p), .025)
    def fur(p): return smax(smin(smin(whole(p), flip(p), .05), hind(p), .05), .004 - p[..., 1], .015)
    # painted like a ship: red below the waterline, a pale stripe, dark above
    line = lambda p: .262 + .10 * np.clip(p[..., 2] - .10, 0, 1) - .02 * np.clip(-p[..., 2], 0, 1); side = lambda p: np.maximum(np.abs(p[..., 0]) - .285, -.60 - p[..., 2])
    hull = paint(fur, lambda p: np.maximum(np.maximum(p[..., 1] - line(p), side(p)), -flip(p) + .010), .009); stripe = paint(fur, lambda p: np.maximum(np.maximum(np.abs(p[..., 1] - line(p) - .018) - .018, side(p)), -flip(p) + .010), .0115)
    mask = paint(head, lambda p: np.minimum(L((p - V(0, .735, .47)) * V(.88, 1.0, .72)) - .148, np.where(p[..., 2] > .2, L((sx(p) - V(.092, .962, .30)) * V(1, 1.5, .5)) - .034, 9.)), .006)
    nose = lambda p: smin(ell(p, (0, .822, .558), (.046, .026, .030)), ell(p, (0, .800, .570), (.018, .020, .016)), .012)
    smile = paint(head, lambda p: np.minimum(np.abs(np.hypot(np.abs(p[..., 0]) - .034, p[..., 1] - .748) - .034) - .0050 + 9 * (p[..., 1] > .746), np.maximum(np.abs(p[..., 0]) - .0050, np.abs(p[..., 1] - .764) - .022)) + 9 * (p[..., 2] < .40), .010)
    tusks = lambda p: cap(sx(p), (.066, .722, .488), (.074, .640, .505), .0175, .004)
    whisk = lambda p: union(p, *[lambda q, i=i: cap(sx(q), (.120, .770 + .016 * i, .470), (.275, .775 + .055 * i, .430), .0055, .0020) for i in (-1, 0, 1)])
    def whistle(p):                                # two brass steam whistles stand where the ears would be
        q = tilt(sx(p), (.140, .985, .12), -.10, -.42); y, r = q[..., 1], np.hypot(q[..., 0], q[..., 2]); d = np.maximum(r - .021, np.abs(y - .03) - .06); d = np.minimum(d, smax(r - .037, np.abs(y - .115) - .042, .006)); d = np.maximum(d, -np.maximum(np.abs(y - .092) - .008, .012 - q[..., 2])); return np.minimum(d, np.minimum(L(q - V(0, .170, 0)) - .020, np.hypot(r - .037, y - .072) - .008))
    # the furnace in the chest
    Z = .372; fr = lambda p: np.hypot(p[..., 0], p[..., 1] - .485)
    door = lambda p: np.minimum(np.minimum(smax(np.abs(fr(p) - .110) - .020, np.abs(p[..., 2] - Z + .02) - .034, .008), np.maximum(np.minimum(np.abs(p[..., 0]) - .0085, np.abs(np.abs(p[..., 0]) - .045) - .0085), np.maximum(fr(p) - .105, np.abs(p[..., 2] - Z) - .009))), block(sx(p) - V(.068, 0, 0), (.062, .485, Z - .02), (.018, .030, .022), .006))
    coals = lambda p: np.maximum(fr(p) - .098, np.abs(p[..., 2] - Z + .025) - .016)
    # paddle wheels under brass covers
    C = V(.345, .275, -.19)
    def wq(p): q = sx(p) - C; return q[..., 0], np.hypot(q[..., 1], q[..., 2]), np.arctan2(q[..., 2], q[..., 1])
    def slab(p, n, half): x, r, a = wq(p); k = np.pi / n; t = np.abs(((a + k) % (2 * k)) - k); return x, r, r * np.sin(np.minimum(t, 1.5)) - half
    def wheel(p): x, r, t = slab(p, 8, .0105); d = np.maximum(np.maximum(t, r - .19), np.abs(np.abs(x) - .036) - .010); d = np.minimum(d, np.hypot(r - .180, np.abs(x) - .036) - .0145); return np.minimum(d, smax(r - .050, np.abs(x) - .066, .008))
    def paddle(p): x, r, t = slab(p, 8, .0125); return smax(np.maximum(t, np.abs(r - .200) - .048), np.abs(x) - .070, .006)
    def cover(p): x, r, a = wq(p); arc = np.abs(a - .15) - 1.25; d = smax(np.maximum(np.abs(r - .276) - .010, np.abs(x) - .088), arc * r, .006); return np.minimum(d, np.minimum(smax(np.maximum(np.abs(r - .262) - .024, np.abs(x - .082) - .010), arc * r, .006), np.maximum(r - .030, np.abs(x - .080) - .016)))
    axle = lambda p: cap(sx(p), (.18, .275, -.19), (.345, .275, -.19), .036)
    def studs(p):
        d = FAR(p); q = sx(p)
        for a in np.linspace(-1.0, 1.3, 7): d = np.minimum(d, L(q - C - V(.092, .262 * np.cos(a), .262 * np.sin(a))) - .0125)
        for a in np.arange(8) * np.pi / 4 + .39: d = np.minimum(d, L(p - V(.110 * np.sin(a), .485 + .110 * np.cos(a), Z + .014)) - .0125)
        return d
    # twin funnels, swept back
    fq = lambda p: tilt(sx(p), (.092, .455, -.115), -.30, -.13); rr = lambda q: np.hypot(q[..., 0], q[..., 2]); R = lambda y: .092 - .035 * np.clip(y, 0, .5)
    def funnel(p): q = fq(p); return np.maximum(smax(rr(q) - R(q[..., 1]), np.abs(q[..., 1] - .15) - .235, .008), -np.maximum(rr(q) - .055, .30 - q[..., 1]))
    band = lambda p: (lambda q: np.maximum(np.abs(rr(q) - R(q[..., 1])) - .008, np.abs(q[..., 1] - .235) - .030))(fq(p))
    def top(p): q = fq(p); y, r = q[..., 1], rr(q); a = np.arctan2(q[..., 0], q[..., 2]); return smax(np.abs(r - .070 - .10 * np.clip(y - .36, 0, .1)) - .017, np.abs(y - .392) - .048 - .010 * np.cos(a * 6) * (y > .39), .008)
    fire = lambda p: (lambda q: np.maximum(rr(q) - .060, np.abs(q[..., 1] - .375) - .010))(fq(p))
    foot = lambda p: (lambda q: np.minimum(smax(np.abs(rr(q) - .098) - .016, np.abs(q[..., 1] - .060) - .018, .008), np.hypot(rr(q) - R(.17), q[..., 1] - .17) - .0095))(fq(p))
    P0 = V(.092, .455, -.115); mouth = [P0 + V(.055 * m, .445, -.145) for m in (1,)][0]; puffs = [((mouth[0], mouth[1], mouth[2]), .072), ((-mouth[0], mouth[1], mouth[2]), .072), ((mouth[0] - .01, mouth[1], mouth[2]), .058), ((-mouth[0] + .01, mouth[1], mouth[2]), .058)]
    def puff(i):
        c, r = puffs[i]
        def f(p):
            d = L(p - V(*c)) - r
            for a in np.arange(5) * 1.2566 + i: d = smin(d, L(p - V(*c) - V(r * .75 * np.cos(a), r * .55 * np.sin(a), r * .55 * np.sin(a * 2 + 1))) - r * .62, .012)
            return d
        return f
    B = [("root", None, (0, 0, 0)), ("body", 0, (0, .12, 0)), ("head", 1, (0, .70, .13)), ("arm_l", 1, (.17, .24, .23)), ("arm_r", 1, (-.17, .24, .23)), ("tail_1", 1, (0, .19, -.42)), ("wheel_l", 1, (.345, .275, -.19)), ("wheel_r", 1, (-.345, .275, -.19)), ("funnel", 1, (0, .46, -.115))] + [(f"puff_{i}", 8, tuple(map(float, puffs[i][0]))) for i in range(4)]
    def soft(v): a = (flip(v) < .012) * ss(.17, .26, np.abs(v[:, 0])) * (v[:, 1] < .32); h = ss(.62, .74, v[:, 1]); t = 1 - ss(-.62, -.40, v[:, 2]); s = v[:, 0] > 0; return {"arm_l": a * s, "arm_r": a * ~s, "head": h * (1 - a), "tail_1": t * (1 - h), "body": np.clip(1 - a - h - t, 0, 1)}
    W = ((-.52, -.005, -.98), (.52, 1.13, .60)); H = ((-.31, .62, .0), (.31, 1.02, .60)); WB = ((-.45, .0, -.48), (.45, .57, .12)); FB = ((-.26, .38, -.42), (.26, .95, .03))
    P = {"fur": (fur, *W, .0105, soft), "hull": (hull, (-.32, -.005, -.66), (.32, .42, .40), .0088, soft), "stripe": (stripe, (-.32, .20, -.66), (.32, .42, .40), .0068, soft), "mask": (mask, *H, .0065, "head"), "nose": (nose, (-.055, .77, .51), (.055, .86, .60), .0045, "head"), "smile": (smile, (-.08, .70, .38), (.08, .80, .60), .0040, "head"), "tusk": (tusks, (-.10, .63, .46), (.10, .75, .53), .0045, "head"), "whisker": (whisk, (-.29, .70, .41), (.29, .85, .49), .0038, "head"), "whistle": (whistle, (-.30, .92, .02), (.30, 1.20, .20), .0055, "head"),
         "door": (door, (-.16, .34, .29), (.16, .63, .41), .0058, "body"), "coal": (coals, (-.11, .37, .31), (.11, .60, .38), .0070, "body"), "wheel": (wheel, *WB, .0068, "wheel_"), "paddle": (paddle, *WB, .0072, "wheel_"), "cover": (cover, *WB, .0078, "body"), "axle": (axle, (-.40, .23, -.24), (.40, .32, -.14), .0080, "body"), "stud": (studs, (-.46, .34, -.48), (.46, .62, .41), .0052, "body"),
         "funnel": (funnel, *FB, .0072, "funnel"), "band": (band, *FB, .0058, "funnel"), "top": (top, *FB, .0060, "funnel"), "foot": (foot, *FB, .0060, "funnel"), "glow": (fire, *FB, .0060, "funnel")}
    for i in range(4): c = puffs[i][0]; P[f"smoke_{i}"] = (puff(i), tuple(x - .15 for x in c), tuple(x + .15 for x in c), .0080, f"puff_{i}")
    look = dict(eye=(.112, .893, .044, .056), iris=((130, 40, 20), (255, 190, 70)), ink=(24, 22, 38), lid=((66, 74, 104, 255), .46), tilt=.010, mouth=(.80, "none"), depth=(.18, .52))
    make("boilpup", B, P, (head, (-.172, .172), (.825, .965), look, "head", .004))

# ---- Parcoil: a snail that delivers the post, with a pillar box for a shell
def parcoil():
    head = lambda p: smin(ell(p, (0, .560, .420), (.195, .175, .175)), ell(sx(p), (.085, .500, .480), (.105, .075, .090)), .05)
    def slug(p):
        d = smin(head(p), chain(p, [(0, .46, .39), (0, .28, .33), (0, .13, .20)], [.125, .135, .140], .05), .06)
        d = smin(d, ell(p, (0, .085, -.12), (.215, .105, .560)), .07); d = smin(d, cap(p, (0, .06, -.55), (0, .045, -.86), .070, .012), .05)
        r = np.abs(p[..., 0]); frill = np.where(p[..., 1] < .10, .014 * np.sin(p[..., 2] * 34) * np.clip(r * 8, 0, 1), 0); return smax(d - frill, .003 - p[..., 1], .015)
    foot = paint(slug, lambda p: np.maximum(p[..., 1] - .050 - .010 * np.sin(p[..., 2] * 34), -p[..., 1]))
    chest = paint(slug, lambda p: np.maximum(np.maximum(np.abs(p[..., 0]) - .095, p[..., 1] - .44), .25 - p[..., 2]))
    stalk = lambda p: chain(sx(p), [(.120, .66, .41), (.165, .79, .43), (.215, .895, .455)], [.036, .026, .021], .01)
    tip = lambda p: L(sx(p) - V(.222, .925, .460)) - .046
    # the pillar box leans back; q is upright inside it
    pq = lambda p: tilt(p, (0, .16, -.17), -.17); rr = lambda q: np.hypot(q[..., 0], q[..., 2]); R = .262
    def box(p): q = pq(p); y, r = q[..., 1], rr(q); d = smax(r - R, np.abs(y - .33) - .37, .018); return np.maximum(d, -np.maximum(np.maximum(np.abs(q[..., 0]) - .135, np.abs(y - .600) - .022), .15 - q[..., 2]))
    def top(p):
        q = pq(p); y, r = q[..., 1], rr(q); a = np.arctan2(q[..., 0], q[..., 2]); d = smax(r - .305 - .010 * np.cos(a * 12), np.abs(y - .715) - .030, .014); return np.minimum(smin(d, smax(ell(q, (0, .735, 0), (.270, .115, .270)), .735 - y, .01), .015), ell(q, (0, .862, 0), (.045, .040, .045)))
    def base(p): q = pq(p); return np.minimum(smax(rr(q) - .288, np.abs(q[..., 1] - .012) - .050, .014), np.maximum(np.hypot(rr(q) - R, q[..., 1] - .490) - .012, -9))
    lip = lambda p: (lambda q: np.maximum(np.maximum(np.maximum(np.abs(q[..., 0]) - .165, np.abs(q[..., 1] - .600) - .046), -np.maximum(np.abs(q[..., 0]) - .135, np.abs(q[..., 1] - .600) - .022)), np.maximum(np.abs(rr(q) - R) - .016, -q[..., 2])))(pq(p))
    dark = lambda p: (lambda q: np.maximum(np.maximum(np.abs(q[..., 0]) - .145, np.abs(q[..., 1] - .600) - .030), np.abs(q[..., 2] - .165) - .012))(pq(p))
    at_ = glyph("@", .300)
    def swirl(p): q = pq(p); return np.maximum(np.maximum(at_(-q[..., 2] * np.sign(q[..., 0]), q[..., 1] - .270), np.abs(rr(q) - R) - .012), .08 - np.abs(q[..., 0]))
    # letters: (middle, turn forward, turn sideways, half width, half height), flat on z
    L_ = [((-.052, .790, .062), .30, .22, .078, .054), ((.060, .805, .050), .22, -.30, .072, .050), ((.268, .985, .475), .15, -.25, .092, .062), ((-.215, .330, .300), .10, .10, .062, .048)]
    def lq(p, i): c, a, b, w, h = L_[i]; return tilt(p, c, a, b), w, h
    def paper(p):
        d = FAR(p)
        for i in range(4): q, w, h = lq(p, i); d = np.minimum(d, block(q, (0, 0, 0), (w, h, .0075), .004))
        return d
    def folds(p):                                  # the flap's V, on both faces
        d = FAR(p)
        for i in range(4): q, w, h = lq(p, i); d = np.minimum(d, np.maximum(np.maximum(np.abs(q[..., 1] - h * (-.05 + 1.0 * np.abs(q[..., 0]) / w)) - .0042, np.abs(q[..., 0]) - w * .95), np.abs(q[..., 2]) - .0095))
        return d
    def hearts(p):
        d = FAR(p)
        for i in range(4): q, w, h = lq(p, i); x, y = np.abs(q[..., 0]), q[..., 1] + h * .05; d = np.minimum(d, np.maximum(np.minimum(np.hypot(x - .0085, y - .005) - .0125, np.maximum(x + np.abs(y) * .9 - .0205, y - .004)), np.abs(q[..., 2]) - .012))
        return d
    # cap, satchel and a parcel tied on top
    C = (0, .742, .385); cq = lambda p: tilt(p, C, .10, -.12)
    def hat(p): q = cq(p); r = rr(q); return smin(smax(r - .108 - .24 * np.clip(q[..., 1], 0, .07), np.abs(q[..., 1] - .022) - .046, .018), ell(q, (0, .062, 0), (.118, .028, .118)), .02)
    def visor(p): q = cq(p); r = np.hypot(q[..., 0], q[..., 2] - .068); return smax(np.maximum(r - .122, .058 - q[..., 2]), np.abs(q[..., 1] + .014 + (q[..., 2] - .08) * .25) - .009, .006)
    def badge(p): q = cq(p); return np.minimum(ell(q, (0, .028, .122), (.026, .022, .013)), np.maximum(np.abs(rr(q) - .113) - .007, np.abs(q[..., 1] + .010) - .008))
    bag = lambda p: smin(block(tilt(p, (-.215, .240, .285), .05, .08), (0, 0, 0), (.088, .078, .052), .026), ell(p, (-.215, .200, .290), (.080, .060, .060)), .02)
    flap = lambda p: (lambda q: smax(np.maximum(np.abs(bag(p)) - .010, -.018 - q[..., 1] + .35 * np.abs(q[..., 0])), -.02 - q[..., 2], .006))(tilt(p, (-.215, .240, .285), .05, .08))
    strap = lambda p: np.maximum(np.abs(slug(p) - .004) - .012, np.maximum(np.abs((p[..., 1] - .335) - (p[..., 0]) * .62) - .024, .08 - p[..., 2]))
    buckle = lambda p: np.minimum(L(p - V(-.215, .205, .352)) - .017, 9.)
    Pc = (0.02, .985, -.375); pc = lambda p: tilt(p, Pc, -.17, .10)
    parcel = lambda p: block(pc(p), (0, 0, 0), (.135, .085, .115), .014)
    string = lambda p: (lambda q: np.minimum(np.maximum(np.abs(parcel(p)) - .007, np.minimum(np.abs(q[..., 0]), np.abs(q[..., 2])) - .011), union(q, *[lambda r, m=m: np.hypot(np.hypot(r[..., 0] - m * .038, (r[..., 1] - .108) * 1.3) - .030, r[..., 2]) - .0085 for m in (-1, 1)])))(pc(p))
    B = [("root", None, (0, 0, 0)), ("body", 0, (0, .08, -.10)), ("head", 1, (0, .30, .34)), ("stalk_l", 2, (.12, .69, .41)), ("stalk_r", 2, (-.12, .69, .41)), ("tail_1", 1, (0, .06, -.46)), ("pack", 1, (0, .16, -.16)), ("flower", 6, (0, .90, -.36))]
    def soft(v): h = ss(.22, .46, v[:, 1]) * (v[:, 2] > .1); t = 1 - ss(-.62, -.44, v[:, 2]); return {"head": h, "tail_1": t, "body": np.clip(1 - h - t, 0, 1)}
    def post(v): a = v[:, 0] > .14; b = (v[:, 0] < -.13) & (v[:, 1] < .5); return {"stalk_l": a * 1., "body": b * 1., "pack": ~(a | b) * 1.}
    Q = ((-.33, .10, -.70), (.33, 1.09, .22)); LT = ((-.31, .25, .04), (.40, 1.08, .52))
    P = {"slug": (slug, (-.26, -.005, -.90), (.26, .76, .62), .0105, soft), "foot": (foot, (-.27, .0, -.90), (.27, .08, .42), .0080, soft), "chest": (chest, (-.11, .05, .24), (.11, .46, .58), .0065, soft), "stalk": (stalk, (-.26, .60, .34), (.26, .94, .50), .0058, "stalk_"), "tip": (tip, (-.28, .86, .40), (.28, .98, .52), .0060, "stalk_"),
         "box": (box, *Q, .0088, "pack"), "top": (top, *Q, .0075, "pack"), "base": (base, *Q, .0070, "pack"), "lip": (lip, *Q, .0055, "pack"), "dark": (dark, *Q, .0070, "pack"), "swirl": (swirl, *Q, .0050, "pack"), "paper": (paper, *LT, .0048, post), "fold": (folds, *LT, .0042, post), "heart": (hearts, *LT, .0042, post),
         "hat": (hat, (-.17, .67, .22), (.17, .87, .54), .0062, "head"), "visor": (visor, (-.17, .67, .38), (.17, .80, .62), .0048, "head"), "badge": (badge, (-.15, .69, .24), (.15, .82, .54), .0042, "head"), "bag": (bag, (-.32, .12, .20), (-.10, .35, .37), .0060, "body"), "flap": (flap, (-.33, .16, .20), (-.10, .36, .38), .0052, "body"), "strap": (strap, (-.24, .18, .06), (.24, .52, .52), .0060, soft), "buckle": (buckle, (-.24, .18, .33), (-.19, .23, .375), .0040, "body"),
         "parcel": (parcel, (-.17, .85, -.55), (.21, 1.12, -.20), .0068, "flower"), "string": (string, (-.17, .85, -.55), (.21, 1.18, -.20), .0050, "flower")}
    look = dict(eye=(.088, .585, .044, .058), iris=((36, 70, 130), (140, 210, 250)), ink=(44, 38, 58), cheek=(.145, .515, (250, 140, 130)), mouth=(.505, "cat"), depth=(.35, .75))
    make("parcoil", B, P, (head, (-.178, .178), (.440, .670), look, "head", .004))

# ---- Flukejaw: the thing that took the harbour, and the ribbon nobody dares to ask about
def tape(p, pts, w, side=(1., 0, 0)):
    """A flat ribbon along the points. w: half its width at each point, side: which way the width lies. Returns the distance to its middle sheet."""
    best = FAR(p)
    for a, b, w0, w1 in zip(pts, pts[1:], w, w[1:]):
        a, b = V(*a), V(*b); t = b - a; l = np.linalg.norm(t); t = t / l; u = V(*side) - t * (V(*side) @ t); u = u / np.linalg.norm(u); q = p - a; s = q @ t; c = np.clip(s, 0, l); best = np.minimum(best, np.sqrt((s - c) ** 2 + (q @ np.cross(t, u)) ** 2 + np.maximum(np.abs(q @ u) - w0 - (w1 - w0) * c / l, 0) ** 2))
    return best
def flukejaw():
    trunk = lambda p: chain(p * V(1.12, 1, 1), [(0, 1.06, .46), (0, 1.13, .02), (0, 1.09, -.50), (0, 1.02, -1.02), (0, 1.03, -1.46)], [.440, .500, .375, .205, .085], .14)
    snout = lambda p: chain(p * V(.92, 1.10, 1), [(0, 1.24, .50), (0, 1.29, .98), (0, 1.275, 1.38)], [.430, .270, .115], .14)
    top = lambda z: .985 + .10 * np.clip(z - .45, 0, 2); low = lambda z: .930 - .46 * np.clip(z - .36, 0, 2)          # the two edges of the open mouth
    whole = lambda p: smin(trunk(p), snout(p), .14)
    upper = lambda p: smax(whole(p), np.minimum(top(p[..., 2]) - .035 * np.cos(np.clip(p[..., 0] * 6, -1.5, 1.5)) - p[..., 1], p[..., 2] - .40) * .9, .02)
    under = lambda p: chain(p * V(.95, 1, 1), [(0, .90, .30), (0, .755, .74), (0, .650, 1.10)], [.400, .270, .110], .12)
    lower = lambda p: smax(under(p), (p[..., 1] - low(p[..., 2])) * .9, .025)
    def fin(p, c, rx, rz, size, bend=.55, t=.036):  # a scythe
        q = tilt(p, c, rx, rz); h = np.clip(q[..., 1] / size[1], 0, 1); return smax(np.maximum(np.abs(q[..., 2] + size[0] * bend * h ** 1.7) - size[0] * .5 * (1 - h ** 1.8) ** .75, np.abs(q[..., 1] - size[1] * .40) - size[1] * .60), np.abs(q[..., 0]) - t * (1 - .8 * h), .02) * .9
    bites = lambda p: union(p, *[lambda q, c=c, r=r: L((q - V(*c)) * V(.4, 1, 1)) - r for c, r in (((0, 1.92, -.66), .070), ((0, 1.72, -.62), .045), ((0, 2.10, -.60), .040), ((0, 1.32, -1.80), .050), ((0, .62, -1.74), .055), ((.86, .74, -.42), .075), ((.70, .82, -.36), .050), ((-.62, .84, -.36), .060), ((-1.02, .66, -.42), .055))])
    side = lambda p: fin(sx(p), (.36, .90, .16), .10, -1.86, (.44, .86)); back = lambda p: fin(p, (0, 1.46, -.12), 0, 0, (.62, .78), .60, .050)
    tail = lambda p: np.minimum(fin(p, (0, 1.05, -1.42), -.62, 0, (.36, .86), .35), fin(p, (0, 1.03, -1.42), -2.50, 0, (.32, .66), -.35)); minor = lambda p: np.minimum(fin(sx(p), (.12, .86, -.78), .10, -2.4, (.22, .30)), fin(p, (0, 1.18, -1.02), 0, 0, (.20, .20)))
    fins = lambda p: smax(union(p, side, back, tail, minor), -bites(p), .008)
    def slits(p):                                  # five deep gills
        d = FAR(p)
        for i in range(5): z = p[..., 2] - .330 + i * .088 + .30 * (p[..., 1] - 1.10) ** 2; d = np.minimum(d, np.maximum(np.abs(z) - .017 * np.clip(1.15 - (np.abs(p[..., 1] - 1.08) / (.27 - .018 * i)) ** 2, 0, 1), np.abs(p[..., 1] - 1.08) - .26 + .018 * i))
        return np.maximum(d, .18 - np.abs(p[..., 0]))
    # small burning eyes, sunk under a brow
    EY = [(1.300, .780, .078, .036), (1.215, .640, .034, .021), (1.350, .610, .030, .019)]
    def on(y, z, f=whole):
        lo, hi = 0., .8
        for _ in range(24): m = (lo + hi) / 2; lo, hi = (m, hi) if f(V(m, y, z)[None])[0] < 0 else (lo, m)
        return lo
    EX = [on(y, z) for y, z, _, _ in EY]; eq = lambda p, i: (lambda q: np.stack([q[..., 0], *turn(q[..., 1], q[..., 2], -.38)], -1))(sx(p) - V(EX[i], EY[i][0], EY[i][1]))
    eyes_ = lambda p, k=1., d=.020: np.minimum.reduce([ell(eq(p, i), (-.012, 0, 0), (d + .012, EY[i][3] * k, EY[i][2] * k)) for i in range(3)])
    brow = lambda p: cap(sx(p), (EX[0] - .030, 1.392, .675), (on(1.325, .905) - .010, 1.318, .905), .052, .028)
    def body(p):
        d = smin(upper(p), brow(p), .035); d = smin(d, fins(p), .055); d = smax(d, -np.maximum(slits(p), np.abs(whole(p)) - .035), .008); return smax(d, -eyes_(p, 1.45, .032), .012)
    embers = lambda p: np.maximum(np.abs(whole(p) + .030) - .010, slits(p) - .012)
    def roof(p): return np.maximum(whole(p) + .045, np.maximum(np.abs(p[..., 1] - top(p[..., 2]) + .012) - .016, .42 - p[..., 2]))
    def bed(p): return np.maximum(under(p) + .038, np.abs(p[..., 1] - low(p[..., 2])) - .014)
    throat = lambda p: ell(p, (0, .935, .46), (.300, .115, .100)); tongue = lambda p: smin(ell(tilt(p, (0, .800, .72), .43), (0, 0, 0), (.120, .045, .230)), ell(p, (0, .885, .52), (.125, .055, .110)), .05)
    def fangs(up):
        T = []; f, line_ = (whole, top) if up else (lower, low)
        for row, (n, inset, size) in enumerate(((17, .030, 1.), (13, .088, .62))):
            for i, a in enumerate(np.linspace(-1.62, 1.62, n)):
                a = a * (.75 + .25 * abs(a) / 1.62); o = V(0, 0, .66); d_ = V(np.sin(a), 0, np.cos(a)); lo, hi = 0., 1.
                for _ in range(24): m = (lo + hi) / 2; q = o + d_ * m; q[1] = line_(q[2]) + (.0 if up else -.012); lo, hi = (m, hi) if f(q[None])[0] < 0 else (lo, m)
                q = o + d_ * (lo - inset); q[1] = line_(q[2]); l = size * (.105 + .055 * ((i * 7) % 3) / 2) * (1. if up else .92) * (1.25 if abs(a) < .5 and i % 2 else 1.); T.append((q, d_, l, .036 * size + .012 * (l / .16)))
        def g(p):
            d = FAR(p); s = -1. if up else 1.
            for c, o, l, w in T:
                q = p - c; near = L(q) < l + .06
                if not near.any(): continue
                y = q[..., 1] * s; k = np.clip(y / l, 0, 1); r = q @ o + .030 * k * k * (1 if up else -.6); t = q @ V(o[2], 0, -o[0]); e = np.maximum(np.hypot(r * 1.7, t) - w * (1 - k) ** .85 - .001, np.maximum(-.04 - y, y - l)) * .75; d = np.where(near, np.minimum(d, e), d)
            return d
        return g
    ash = paint(body, lambda p: np.maximum(p[..., 1] - .905 - .030 * (np.abs(((p[..., 2] * 5.5) % 1) - .5) * 4 - 1) - .05 * np.sin(p[..., 2] * 3), np.abs(p[..., 0]) - .47), .008); chin = paint(lower, lambda p: p[..., 1] - low(p[..., 2]) + .115 + .022 * (np.abs(((p[..., 2] * 7) % 1) - .5) * 4 - 1), .007)
    SC = [((1.52, .30), (1.18, .56)), ((1.50, .36), (1.24, .60)), ((1.40, -.62), (1.08, -.78)), ((1.36, -.55), (1.16, -.66)), ((1.36, 1.08), (1.17, 1.16))]
    scars = paint(body, lambda p: np.maximum(np.minimum.reduce([(lambda s: np.hypot(p[..., 1] - a[0] - (b[0] - a[0]) * s, p[..., 2] - a[1] - (b[1] - a[1]) * s) - .013 * np.sin(np.pi * np.clip(s, .04, .96)) ** .6)(np.clip(((p[..., 1] - a[0]) * (b[0] - a[0]) + (p[..., 2] - a[1]) * (b[1] - a[1])) / ((b[0] - a[0]) ** 2 + (b[1] - a[1]) ** 2), 0, 1)) for a, b in SC]), .04 - p[..., 0]), .008)
    def spines(p):                                 # torn plates down the back
        d = FAR(p)
        for i, z in enumerate((.42, .24, -.62, -.76, -.89, -1.14, -1.25, -1.35)): y = float(1.13 + np.interp(z, [-1.46, -1.02, -.50, .02, .46], [-.015, .10, .335, .50, .43])); l = (.10, .13, .17, .15, .12, .10, .08, .06)[i]; d = np.minimum(d, cap(p * V(1.6, 1, 1), (0, y - .04, z), (0, y + l, z - l * .95), .046, .004))
        return d
    # two old harpoons that did not help
    HP = [((.150, 1.500, .110), (.330, 2.020, -.120)), ((-.235, 1.430, -.330), (-.520, 1.800, -.560))]
    shaft = lambda p: np.minimum.reduce([smax(cap(p, a, b, .021), -(L(p - V(*b)) - .030 - .010 * np.sin(p[..., 0] * 190) * np.sin(p[..., 2] * 170)), .003) for a, b in HP]); socket = lambda p: np.minimum.reduce([cap(p, a, tuple(V(*a) + (V(*b) - V(*a)) * .30), .034, .030) for a, b in HP])
    wrap = lambda p: np.minimum.reduce([(lambda c, u: (lambda q, s: np.hypot(np.sqrt(np.maximum((q * q).sum(-1) - s * s, 0)) - .030, np.abs(((s / .024) % 1) - .5) * .024) - .0125 + 9 * (np.abs(s) > .050))(p - c, (p - c) @ u))((V(*a) + (V(*b) - V(*a)) * .45).astype(np.float32), ((V(*b) - V(*a)) / np.linalg.norm(V(*b) - V(*a))).astype(np.float32)) for a, b in HP] + [rope(p, [(.232, 1.735, .005), (.300, 1.640, -.040), (.335, 1.530, -.150), (.330, 1.520, -.300)], [.013, .013, .013, .006], .004, 5)])
    # the ribbon: tied right round it behind the head, with a bow on top and two long tails
    def sash(p): z = p[..., 2] - .455 + .22 * (p[..., 1] - 1.1); return smax(np.abs(whole(p) - .012) - .011, np.abs(z) - .060 - .006 * np.sin(p[..., 1] * 24 + p[..., 0] * 20), .006)
    RB = V(0, 1.570, .350); rb = lambda p: tilt(p, tuple(RB), -.18, 0)
    def loops(p):                                  # two open loops of satin
        q = rb(p); x = np.abs(q[..., 0]); y = q[..., 1] - .30 * x + .16 * x * x; z = q[..., 2] + .10 * x; t = np.clip(x / .50, 0, 1); tip = np.sqrt(np.clip(1 - (np.maximum(t - .66, 0) / .39) ** 2, .05, 1)); half = .098 * np.sin(np.pi * np.clip(t, .02, 1) ** .75) ** .8 + .012
        e = np.where(x < .50, np.abs(np.abs(z) - half), np.hypot(x - .50, np.maximum(np.abs(z) - .012, 0))); h = (.042 + .170 * np.sin(np.pi * t * .62) ** .9) * tip; crease = .012 * np.sin((y / h) * 7) * np.clip(1 - t * 1.25, 0, 1)
        return smax(e - .017 + crease, np.maximum(np.abs(y) - h, x - .515), .012) * .75
    knot = lambda p: ell(rb(p), (0, .010, .005), (.078, .085, .095)) + .006 * np.sin(rb(p)[..., 0] * 80 + rb(p)[..., 1] * 20)
    ST = [smooth([(m * .03, 1.560, .310), (m * .20, 1.640, .120), (m * .30, 1.600, -.130), (m * .42, 1.700, -.400), (m * .46, 1.620, -.700), (m * .58, 1.690, -.960)], 6) for m in (1, -1)]
    def streamers(p):
        d = FAR(p)
        for m, s in zip((1, -1), ST): d = np.minimum(d, tape(p, s, np.interp(np.linspace(0, 1, len(s)), [0, .2, 1], [.030, .070, .098]).tolist(), (m * .75, .65, .1)))
        return d - .010
    B = [("root", None, (0, 0, 0)), ("body", 0, (0, 1.08, .05)), ("head", 1, (0, 1.10, .40)), ("jaw", 2, (0, .93, .36)), ("arm_l", 1, (.34, .92, .14)), ("arm_r", 1, (-.34, .92, .14)), ("tail_1", 1, (0, 1.08, -.50)), ("tail_2", 6, (0, 1.03, -1.12)), ("bow", 1, (0, 1.53, .33)), ("ribbon", 8, (0, 1.58, .22))]
    def swim(v):
        z = v[:, 2]; a = ss(-.62, -.28, z); t2 = 1 - ss(-1.28, -.96, z); f = ss(.40, .54, np.abs(v[:, 0])) * (v[:, 1] < 1.02) * (z < .45); s = v[:, 0] > 0
        h = ss(.42, .60, z) * (1 - f); return {"tail_2": t2 * (1 - f), "tail_1": (1 - a) * (1 - t2) * (1 - f), "arm_l": f * s, "arm_r": f * ~s, "head": h, "body": np.clip(a * (1 - f) - h, 0, 1)}
    W = ((-1.24, .26, -2.20), (1.24, 2.32, 1.56)); BW = ((-.56, 1.36, .14), (.56, 1.95, .56))
    P = {"skin": (body, *W, .0165, swim), "jaw": (lower, (-.46, .36, .0), (.46, .97, 1.26), .0110, "jaw"), "ash": (ash, (-.48, .55, -1.5), (.48, 1.02, .62), .0110, swim), "chin": (chin, (-.46, .36, .0), (.46, .90, 1.26), .0090, "jaw"), "gum": (roof, (-.46, .94, .38), (.46, 1.13, 1.36), .0090, "head"), "bed": (bed, (-.44, .50, .02), (.44, 1.0, 1.2), .0090, "jaw"), "throat": (throat, (-.32, .80, .34), (.32, 1.07, .58), .0110, "head"), "tongue": (tongue, (-.16, .64, .38), (.16, .97, .98), .0085, "jaw"),
         "teeth": (fangs(True), (-.48, .72, .30), (.48, 1.16, 1.44), .0070, "head"), "fangs": (fangs(False), (-.46, .46, .30), (.46, 1.16, 1.24), .0070, "jaw"), "eye": (eyes_, (-.52, 1.20, .58), (.52, 1.40, .88), .0055, "head"), "gill": (embers, (-.52, .78, -.10), (.52, 1.40, .40), .0085, swim), "scar": (scars, (.0, 1.02, -.86), (.56, 1.58, 1.24), .0075, swim), "spine": (spines, (-.05, 1.0, -1.46), (.05, 1.78, .50), .0070, swim),
         "shaft": (shaft, (-.58, 1.38, -.62), (.40, 2.08, .18), .0062, "body"), "socket": (socket, (-.40, 1.36, -.46), (.28, 1.70, .18), .0062, "body"), "cord": (wrap, (-.46, 1.48, -.50), (.38, 1.80, .06), .0052, "body"), "sash": (sash, (-.50, .52, .20), (.50, 1.64, .70), .0085, "body"), "bow": (loops, *BW, .0072, "bow"), "knot": (knot, (-.10, 1.46, .23), (.10, 1.68, .47), .0065, "bow"), "tails": (streamers, (-.72, 1.38, -1.02), (.72, 1.84, .36), .0080, "ribbon")}
    make("flukejaw", B, P)

ALL = ("beakerbill", "bellopus", "barbotter", "boilpup", "parcoil", "flukejaw")
if __name__ == "__main__":
    for n in sys.argv[1:] or ALL: globals()[n]()

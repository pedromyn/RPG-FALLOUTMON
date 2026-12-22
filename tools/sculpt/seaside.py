"""Sculpts the monsters of the drowned seaside town into godot/showcase/<name>.glb with a face sheet each:
Letterbill, Bellopus, Barbotter, Boilpup, Terracoil and Flukejaw.
Usage: python tools/sculpt/seaside.py [name ...]      (needs numpy, pillow and fast-simplification)
"""
from newcomers import *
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
def make(name, bones, parts, face=None, keep=.45):
    """parts: name -> (shape, low corner, high corner, step, bone). The bone is a name, a name ending in _ (left or right by side),
    or a function that takes the points and returns {bone: weight}."""
    names = [b[0] for b in bones]; made, bind = {}, {}
    for k, (f, lo, hi, h, bone) in parts.items(): made[k] = thin(f, mesh(f, lo, hi, h), keep); bind[k] = bone
    if face: head, x, y, look, bone, off = face; made["face"] = patch(head, x, y, 44, 30, off, look.get("depth", (0, .7))); bind["face"] = bone
    def weights(part, v):
        W = np.zeros((len(v), len(bones)), np.float32); b = bind[part]
        if callable(b): b = b(v)
        elif b.endswith("_"): l = ss(-.02, .02, v[:, 0]); b = {b + "l": l, b + "r": 1 - l}
        else: b = {b: 1.}
        for bone, w in b.items(): W[:, names.index(bone)] += w
        o = np.argsort(-W, 1)[:, :4]; w = np.take_along_axis(W, o, 1); return o.astype(np.uint8), (w / np.maximum(w.sum(1, keepdims=True), 1e-6)).astype(np.float32)
    write_glb(OUT / f"{name}.glb", name.capitalize(), made, bones, weights)
    if face: (caret_sheet if "caret" in look else sheet)(x, y, styled(name, look)).save(OUT / f"{name}_face.png")
def rise(lo, hi, low="body", high="head"): return lambda v: (lambda h: {low: 1 - h, high: h})(ss(lo, hi, v[:, 1]))

# ---- Letterbill: a pelican whose pouch is a postbox ---------------------
def letterbill():
    head = lambda p: ell(p, (0, 1.02, .10), (.215, .195, .200))
    def body(p):
        d = smin(ell(p, (0, .47, -.06), (.250, .230, .310)), cap(p, (0, .50, -.28), (0, .56, -.44), .110, .035), .08)
        d = smin(d, cap(p, (0, .56, .06), (0, .92, .08), .150, .110), .08); return smin(d, head(p), .06)
    def crest(p): return np.minimum(np.minimum(cap(p, (0, 1.10, -.06), (0, 1.13, -.24), .040, .006), cap(p, (0, 1.04, -.08), (0, 1.02, -.25), .042, .006)), cap(p, (0, .98, -.06), (0, .92, -.21), .036, .006))
    def wings(p):
        q = sx(p); y, z = turn(q[..., 1] - .51, q[..., 2] + .08, -.30); row = np.clip(np.floor((-z + .16) / .13), 0, 3); f = (-z + .16) / .13 - row
        return smax(ell(np.stack([q[..., 0], y, z], -1), (.200, 0, -.02), (.085, .160, .280)) - .013 * f - .008 * np.abs(np.sin(y * 36)) * f, .12 - q[..., 0], .02)
    def quills(p):
        q = sx(p); d = FAR(p)
        for i, (y, z, l) in enumerate(((.46, -.32, .20), (.41, -.29, .18), (.51, -.33, .17))): d = np.minimum(d, ell(np.stack([q[..., 0], *turn(q[..., 1] - y, q[..., 2] - z, -.34)], -1), (.185 + .012 * i, 0, -.06), (.020, .040, l)))
        return d
    def legs(p):
        q = sx(p); d = cap(q, (.105, .28, -.02), (.110, .05, .0), .026, .022); x, z = turn(q[..., 0] - .112, q[..., 2], .22); k = np.clip((z + .05) / .22, 0, 1)
        return smin(d, smax(np.maximum(np.abs(x) - .025 - .085 * k, np.abs(z - .06) - .105 - .016 * np.abs(np.cos(x * 34))), np.abs(q[..., 1] - .022) - .020 + .008 * np.abs(np.cos(x * 34)), .012), .02)
    # the bill lies on the box like a lid
    bill = lambda p: smin(smax(ell(p, (0, .955, .50), (.150, .046, .360)), .930 - p[..., 1], .012), cap(p, (0, .948, .825), (0, .928, .862), .036, .024), .03)
    pouch = lambda p: smin(block(p, (0, .795, .485), (.158, .130, .235), .035), ell(p, (0, .695, .455), (.130, .080, .190)), .05)
    trim = lambda p: np.maximum(np.minimum(np.abs(p[..., 1] - .908) - .016, np.maximum(np.abs(p[..., 1] - .715) - .010, 9 * (p[..., 2] < .2))), np.abs(pouch(p) - .006) - .012)
    slot = lambda p: block(p, (0, .845, .720), (.112, .017, .008), .006)
    plate = lambda p: block(p, (0, .772, .721), (.066, .030, .006), .004)
    def letter(p): return block(tilt(p, (.012, .826, .772), .85, .10), (0, 0, 0), (.082, .0065, .058), .004)
    def seal(p): q = tilt(p, (.012, .826, .772), .85, .10); return np.maximum(np.hypot(q[..., 0], q[..., 2] - .004) - .017, np.abs(q[..., 1] - .007) - .006)
    pole = lambda p: np.minimum(cap(p, (.172, .770, .42), (.172, .975, .42), .010), L(p - V(.168, .770, .42)) - .022)
    flag = lambda p: block(p, (.172, .955, .468), (.008, .034, .054), .006)
    # a postman's cap that slid to one side
    C = (0.015, 1.200, .075)
    def capq(p): return tilt(p, C, .16, -.14)
    def hat(p): q = capq(p); r = np.hypot(q[..., 0], q[..., 2]); return smin(smax(r - .128 - .22 * np.clip(q[..., 1], 0, .08), np.abs(q[..., 1] - .025) - .052, .02), ell(q, (0, .070, 0), (.135, .030, .135)), .02)
    def visor(p): q = capq(p); r = np.hypot(q[..., 0], q[..., 2] - .080); return smax(np.maximum(r - .145, .070 - q[..., 2]), np.abs(q[..., 1] + .018 + (q[..., 2] - .10) * .22) - .010, .006)
    def badge(p): q = capq(p); return np.minimum(ell(q, (0, .030, .140), (.028, .024, .014)), np.maximum(np.abs(np.hypot(q[..., 0], q[..., 2]) - .134) - .007, np.abs(q[..., 1] + .010) - .009))
    B = [("root", None, (0, 0, 0)), ("body", 0, (0, .30, 0)), ("head", 1, (0, .84, .06)), ("jaw", 2, (0, .925, .26)), ("arm_l", 1, (.18, .60, .08)), ("arm_r", 1, (-.18, .60, .08)), ("leg_l", 0, (.105, .28, -.02)), ("leg_r", 0, (-.105, .28, -.02)), ("flag", 3, (.172, .77, .42))]
    P = {"feather": (body, (-.30, .20, -.52), (.30, 1.24, .34), .010, rise(.66, .92)), "crest": (crest, (-.06, .88, -.28), (.06, 1.18, .02), .0065, "head"), "wing": (wings, (-.31, .28, -.44), (.31, .72, .26), .0080, "arm_"), "quill": (quills, (-.23, .16, -.62), (.23, .62, -.12), .0070, "arm_"),
         "leg": (legs, (-.26, -.005, -.09), (.26, .32, .22), .0065, "leg_"), "bill": (bill, (-.17, .87, .12), (.17, 1.02, .90), .0065, "head"), "box": (pouch, (-.18, .59, .22), (.18, .95, .74), .0085, "jaw"), "trim": (trim, (-.19, .69, .22), (.19, .94, .75), .0065, "jaw"),
         "slot": (slot, (-.125, .82, .705), (.125, .87, .735), .0045, "jaw"), "plate": (plate, (-.075, .735, .71), (.075, .81, .732), .0040, "jaw"), "paper": (letter, (-.10, .75, .70), (.12, .90, .84), .0045, "jaw"), "seal": (seal, (-.02, .79, .74), (.045, .86, .81), .0035, "jaw"),
         "pole": (pole, (.145, .74, .39), (.195, .99, .45), .0045, "flag"), "flag": (flag, (.155, .91, .40), (.19, 1.0, .53), .0045, "flag"), "hat": (hat, (-.16, 1.08, -.13), (.20, 1.32, .23), .0070, "head"), "visor": (visor, (-.17, 1.06, .10), (.20, 1.28, .34), .0050, "head"), "badge": (badge, (-.15, 1.11, -.12), (.19, 1.26, .24), .0045, "head")}
    look = dict(eye=(.108, 1.055, .046, .058), iris=((30, 84, 150), (130, 214, 250)), ink=(34, 36, 60), cheek=(.158, .985, (255, 160, 140)), mouth=(1., "none"), depth=(.10, .40))
    make("letterbill", B, P, (head, (-.198, .198), (.945, 1.135), look, "head", .004))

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
    hose = lambda p: rope(p, [(0, .90, -.29), (0, .97, -.42), (.05, .88, -.52), (.10, .70, -.47), (.17, .58, -.50), (.25, .60, -.60)], [.036, .036, .036, .034, .034, .040], .01, 6) - .006 * np.sin(p[..., 1] * 150 + p[..., 0] * 90)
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
    H = ((-.38, .42, -.38), (.38, 1.20, .38)); T = ((-.78, -.005, -.78), (.78, .52, .78))
    P = {"skin": (head, (-.30, .43, -.28), (.30, 1.0, .31), .012, "head"), "arms": (arms, *T, .0110, reach), "cups": (cups, *T, .0085, reach), "helmet": (helmet, *H, .0090, "head"), "brass": (brass, *H, .0080, "head"), "plate": (plate, (-.37, .28, -.37), (.37, .45, .37), .0085, "body"),
         "bolt": (bolts, (-.33, .34, -.33), (.33, 1.0, .34), .0060, rise(.42, .44)), "bars": (bars, (-.36, .66, -.12), (.36, .86, .08), .0052, "head"), "patina": (patina, *H, .0080, "head"), "hose": (hose, (-.05, .53, -.66), (.31, 1.02, -.24), .0070, "head"), "pane": (pane, (-.24, .48, .20), (.24, .97, .36), .0080, "head")}
    look = dict(eye=(.092, .745, .056, .072), iris=((150, 60, 20), (255, 206, 96)), ink=(62, 26, 50), cheek=(.158, .665, (255, 120, 130)), mouth=(.655, "small"), grin=.034)
    make("bellopus", B, P, (head, (-.205, .205), (.575, .865), look, "head", .004))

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

# ---- Terracoil: a snail that moved into a flowerpot ---------------------
def terracoil():
    head = lambda p: smin(ell(p, (0, .560, .420), (.195, .175, .175)), ell(sx(p), (.085, .500, .480), (.105, .075, .090)), .05)
    def slug(p):
        d = smin(head(p), chain(p, [(0, .46, .39), (0, .28, .33), (0, .13, .20)], [.125, .135, .140], .05), .06)
        flat = lambda q: ell(q, (0, .085, -.12), (.215, .105, .560)); d = smin(d, flat(p), .07); d = smin(d, cap(p, (0, .06, -.55), (0, .045, -.86), .070, .012), .05)
        r = np.abs(p[..., 0]); frill = np.where(p[..., 1] < .10, .014 * np.sin(p[..., 2] * 34) * np.clip(r * 8, 0, 1), 0); return smax(d - frill, .003 - p[..., 1], .015)
    foot = paint(slug, lambda p: np.maximum(p[..., 1] - .050 - .010 * np.sin(p[..., 2] * 34), -p[..., 1]))
    chest = paint(slug, lambda p: np.maximum(np.maximum(np.abs(p[..., 0]) - .095, p[..., 1] - .44), .25 - p[..., 2]))
    stalk = lambda p: chain(sx(p), [(.085, .69, .40), (.120, .80, .41), (.165, .885, .44)], [.036, .026, .022], .01)
    def bud(p): q = sx(p) - V(.175, .925, .445); a = np.arctan2(q[..., 0], q[..., 2]); return ell(q, (0, 0, 0), (.050, .058, .050)) - .005 * np.cos(a * 5) * np.clip(1 - q[..., 1] * 9, 0, 1)
    sepal = lambda p: (lambda q, a: np.maximum(np.abs(ell(q, (0, 0, 0), (.054, .062, .054))) - .006, q[..., 1] + .010 - .020 * np.cos(a * 5)))(sx(p) - V(.175, .925, .445), np.arctan2(sx(p)[..., 0] - .175, p[..., 2] - .445))
    # the pot leans back, with a snail's coil pressed into the clay
    pq = lambda p: tilt(p, (0, .16, -.16), -.20); rr = lambda q: np.hypot(q[..., 0], q[..., 2])
    wide = lambda y: .205 + .235 * y
    def pot(p):
        q = pq(p); y, r = q[..., 1], rr(q); d = smax((r - wide(y)) * .97, np.abs(y - .20) - .20, .025); d = smin(d, smax(r - .335, np.abs(y - .425) - .050, .018), .008); d = np.maximum(d, -np.maximum(r - .285, .37 - y))
        return smax(d, -(L(q - V(.24, .490, .24)) - .085 + .014 * np.sin(q[..., 0] * 50) * np.sin(q[..., 2] * 60)), .008)
    def coil(p):
        q = sx(pq(p)); y, z = q[..., 1] - .200, q[..., 2]; r = np.hypot(y, z); a = np.arctan2(y, z); s = .0285; k = (r / s - a / (2 * np.pi) + .2) % 1
        return np.maximum(np.maximum(np.abs(k - .5) * s - .0075, r - .128 + .010 * (a / np.pi)), np.maximum(np.abs(rr(q) - wide(q[..., 1])) - .010, .1 - q[..., 0]))
    band = lambda p: (lambda q: np.maximum(np.abs(rr(q) - .335) - .007, np.abs(q[..., 1] - .425 - .016 * np.sin(np.arctan2(q[..., 0], q[..., 2]) * 14)) - .009))(pq(p))
    soil = lambda p: (lambda q: np.maximum(rr(q) - .292, np.abs(q[..., 1] - .400 - .030 * (1 - (rr(q) / .29) ** 2)) - .030) + .006 * np.sin(q[..., 0] * 60) * np.sin(q[..., 2] * 55))(pq(p))
    leafs = [(.4, .34, .62), (1.5, .38, .40), (2.6, .36, .66), (3.7, .40, .42), (4.8, .35, .60), (5.7, .33, .38), (3.1, .24, .95), (.9, .22, 1.0)]
    def leaf(p, vein):                             # big round leaves, notched like a monstera
        q0 = pq(p) - V(0, .42, 0); d = FAR(p)
        for i, (a, l, up) in enumerate(leafs):
            x, z = turn(q0[..., 0], q0[..., 2], -a + np.pi / 2); x, z = z, x; u, w = turn(z, q0[..., 1], up); t = (u - .06) / l; bend = w + .55 * np.clip(t, 0, 2) ** 2 * l * .55
            half = l * .40 * np.sqrt(np.clip(np.sin(np.pi * np.clip(t, 0, 1) ** .72), 0, 1)); notch = .34 * half * np.clip(np.cos(t * 26), 0, 1) ** 3 * (t > .2)
            if vein: e = np.maximum(np.abs(x) - .008 * (1.2 - np.clip(t, 0, 1)), (np.abs(t - .43) - .49) * l); d = np.minimum(d, np.maximum(e, np.abs(bend + .12 * np.abs(x) - .006) - .008))
            else: d = np.minimum(d, np.minimum(smax(np.maximum(np.abs(x) - half + notch, np.abs(t - .5) * l - .5 * l) * .75, np.abs(bend + .12 * np.abs(x)) - .010, .006), np.maximum(np.hypot(x, bend) - .012, np.abs(u - .04) - .06)))
        return d
    F = V(.02, 1.02, -.24)                         # the flower that opens on top
    stem = lambda p: rope(p, [(0, .56, -.24), (.03, .74, -.27), (0, .90, -.27), tuple(F)], [.022, .019, .017, .020], .01)
    def bloom(p, ringed):
        q = tilt(p, F, .62, 0.); r = rr(q); a = np.arctan2(q[..., 0], q[..., 2]); n, size, lift, off = (6, .185, .45, 0) if ringed == 0 else (5, .115, .9, .5)
        c = np.abs(np.cos((a * n + off * np.pi) / 2)) ** .55; return smax((r - size * (.42 + .58 * c)) * .7, np.abs(q[..., 1] - lift * r + 1.6 * r * r * (ringed == 0) - .012) - .011, .008)
    heart = lambda p: ell(tilt(p, F, .62, 0.), (0, .035, 0), (.036, .044, .036))
    vine = lambda p: rope(p, [(-.20, .60, -.16), (-.32, .64, -.06), (-.385, .52, -.02), (-.36, .38, -.02), (-.375, .27, .01)], [.013, .013, .012, .011, .008], .01)
    def vleaf(p):
        d = FAR(p)
        for c, z in (((-.415, .53, .02), .5), ((-.330, .455, .035), -.6), ((-.405, .375, .0), .6), ((-.360, .29, .045), -.3), ((-.385, .235, .01), .1)): d = np.minimum(d, ell(tilt(p, c, .3, z), (0, 0, 0), (.036, .046, .013)))
        return d
    B = [("root", None, (0, 0, 0)), ("body", 0, (0, .08, -.10)), ("head", 1, (0, .30, .34)), ("stalk_l", 2, (.085, .69, .40)), ("stalk_r", 2, (-.085, .69, .40)), ("tail_1", 1, (0, .06, -.46)), ("pack", 1, (0, .16, -.16)), ("flower", 6, (0, .58, -.24))]
    def soft(v): h = ss(.22, .46, v[:, 1]) * (v[:, 2] > .1); t = ss(-.44, -.62, v[:, 2]) if False else 1 - ss(-.62, -.44, v[:, 2]); return {"head": h, "tail_1": t, "body": np.clip(1 - h - t, 0, 1)}
    Q = ((-.40, .12, -.62), (.40, .72, .28)); LF = ((-.52, .44, -.72), (.52, 1.10, .26)); FL = ((-.21, .82, -.42), (.25, 1.24, .02))
    P = {"slug": (slug, (-.26, -.005, -.90), (.26, .76, .62), .0105, soft), "foot": (foot, (-.27, .0, -.90), (.27, .08, .42), .0080, soft), "chest": (chest, (-.11, .05, .24), (.11, .46, .58), .0065, soft), "stalk": (stalk, (-.21, .64, .34), (.21, .92, .49), .0058, "stalk_"), "bud": (bud, (-.24, .85, .38), (.24, 1.0, .51), .0055, "stalk_"), "sepal": (sepal, (-.25, .85, .37), (.25, .96, .52), .0045, "stalk_"),
         "pot": (pot, *Q, .0088, "pack"), "coil": (coil, *Q, .0055, "pack"), "band": (band, *Q, .0060, "pack"), "soil": (soil, *Q, .0085, "pack"), "leaf": (lambda p: leaf(p, 0), *LF, .0078, "pack"), "vein": (lambda p: leaf(p, 1), *LF, .0068, "pack"), "stem": (stem, (-.05, .52, -.32), (.08, 1.05, -.18), .0060, "flower"),
         "petal": (lambda p: bloom(p, 0), *FL, .0062, "flower"), "petal_in": (lambda p: bloom(p, 1), *FL, .0055, "flower"), "pollen": (heart, *FL, .0055, "flower"), "vine": (vine, (-.42, .24, -.20), (-.17, .68, .05), .0050, "pack"), "vleaf": (vleaf, (-.47, .17, -.06), (-.28, .60, .10), .0050, "pack")}
    look = dict(eye=(.088, .585, .044, .058), iris=((40, 100, 40), (220, 240, 110)), ink=(58, 42, 46), lash=1, cheek=(.140, .520, (250, 140, 130)), mouth=(.505, "small"), grin=.032, depth=(.35, .75))
    make("terracoil", B, P, (head, (-.178, .178), (.440, .670), look, "head", .004))

# ---- Flukejaw: a shark with a ship's anchor for a spine and a tail ------
def flukejaw():
    head = lambda p: smin(ell(p, (0, .760, .60), (.370, .315, .420)), ell(p, (0, .800, .88), (.200, .140, .345)), .11)
    lower = lambda p: ell(p, (0, .600, .66), (.300, .170, .330))
    trunk = lambda p: chain(p, [(0, .70, .45), (0, .72, .05), (0, .74, -.40), (0, .77, -.85), (0, .78, -1.12)], [.345, .345, .245, .125, .075], .10)
    whole = lambda p: smin(smin(head(p), lower(p), .05), trunk(p), .10)
    lip = lambda p: .665 - .30 * np.clip(np.abs(p[..., 0]) - .05, 0, 1) ** 1.5 * -1 - .0 * p[..., 2]            # the grin climbs towards the cheeks
    def bite(p): return smax(np.abs(p[..., 1] - lip(p) + .030) - .074 * np.clip((p[..., 2] - .50) / .34, 0, 1) ** .6, .56 - p[..., 2], .015)
    def gills(p):
        d = FAR(p)
        for i in range(3): z = p[..., 2] - .22 + i * .085 + .25 * (p[..., 1] - .74) ** 2; d = np.minimum(d, np.maximum(np.abs(z + .10 * (p[..., 1] - .74)) - .011, np.abs(p[..., 1] - .74) - .115 + .015 * i))
        return np.maximum(d, .2 - np.abs(p[..., 0]))
    def fin(p, c, rx, rz, size):                   # a curved blade
        q = tilt(p, c, rx, rz); h = np.clip(q[..., 1] / size[1], 0, 1); return smax(np.maximum(np.abs(q[..., 2] + size[0] * .55 * h ** 1.6) - size[0] * .5 * (1 - h ** 1.7) ** .7, np.abs(q[..., 1] - size[1] * .42) - size[1] * .58), np.abs(q[..., 0]) - .034 * (1 - .75 * h), .02)
    sides = lambda p: fin(sx(p), (.235, .600, .18), 0, -2.02, (.340, .480))
    small = lambda p: np.minimum(fin(sx(p), (.10, .60, -.52), 0, -2.4, (.170, .210)), fin(p, (0, .92, -.20), 0, 0, (.340, .400)))
    def body(p):
        d = smin(whole(p), sides(p), .05); d = smin(d, small(p), .03); d = smax(d, -bite(p), .015); return smax(d, -np.maximum(gills(p), np.abs(whole(p)) - .016), .006)
    def gum(p): return smax(whole(p) + .034, np.maximum(np.abs(p[..., 1] - lip(p) + .030) - .085, .55 - p[..., 2]), .01)
    def teeth(p):
        d = FAR(p); X = np.linspace(-.262, .262, 11)
        for up in (1, -1):
            for i, x in enumerate(X if up > 0 else (X[1:] + X[:-1]) / 2):
                y = .665 + .30 * max(abs(x) - .05, 0) ** 1.5 + (.034 if up > 0 else -.094); lo, hi = .3, 1.4
                for _ in range(24): m = (lo + hi) / 2; lo, hi = (m, hi) if whole(V(x, y - .03 * up, m)[None])[0] < 0 else (lo, m)
                n = V(x * .9, 0, .5); n /= np.linalg.norm(n); b = V(x, y, lo) - n * .034; long = (.082 if i % 2 == 0 else .066) * (1. if up > 0 else .85)
                d = np.minimum(d, cap(p, b, b + n * .010 - V(0, long * up, 0), .027, .003))
        return d
    pale = paint(body, lambda p: np.maximum(p[..., 1] - .615 - .035 * np.sin(p[..., 2] * 5 + 1) - .10 * np.clip(p[..., 2] - .5, 0, 1), -p[..., 1]), .011)
    # the anchor: ring at the nape, stock across the shoulders, shank down the spine, arms and flukes for a tail
    top = lambda z: float(np.interp(z, [-1.2, -.85, -.40, .05, .30], [.80, .885, 1.00, 1.090, 1.095]))
    Z = np.linspace(.26, -1.18, 9)
    shank = lambda p: chain(p, [(0, top(z), z) for z in Z], np.linspace(.046, .066, 9).tolist(), .01)
    stock = lambda p: np.minimum(cap(sx(p), (0, 1.095, .13), (.46, 1.085, .06), .036, .028), L(sx(p) - V(.480, 1.085, .055)) - .058)
    hoop = lambda p: np.minimum(np.hypot(np.hypot(p[..., 1] - 1.185, p[..., 2] - .335) - .085, p[..., 0]) - .022, np.maximum(L(p - V(0, 1.10, .27)) - .070, np.abs(p[..., 0]) - .048))
    A = [(0, .80, -1.20), (0, 1.02, -1.27), (0, 1.22, -1.40), (0, 1.38, -1.60)]; D = [(0, .80, -1.20), (0, .60, -1.27), (0, .42, -1.40), (0, .28, -1.58)]
    claw = lambda p: np.minimum(rope(p, A, [.078, .064, .050, .030], .01), rope(p, D, [.078, .062, .048, .030], .01))
    def flukes(p):                                 # the spade at each end
        d = FAR(p)
        for (c, r) in (((0, 1.335, -1.52), .66), ((0, .325, -1.50), np.pi - .70)):
            q = tilt(p, c, -r); t = np.clip((q[..., 1] + .13) / .27, 0, 1); d = np.minimum(d, smax(np.maximum(np.abs(q[..., 0]) - .125 * (1 - t) ** .75 - .004, np.abs(q[..., 1]) - .135) * .8, np.abs(q[..., 2] - .030) - .017, .008))
        return d
    crown = lambda p: smin(ell(p, (0, .80, -1.20), (.085, .115, .100)), cap(p, (0, .80, -1.2), (0, .80, -1.34), .055, .010), .03)
    iron = lambda p: union(p, shank, stock, claw, flukes, crown)
    rust = paint(iron, lambda p: .030 - .055 * (np.sin(p[..., 0] * 23 + 2) * np.sin(p[..., 1] * 19 + 1) + np.sin(p[..., 2] * 17) * np.sin(p[..., 0] * 11 + p[..., 1] * 13)), .006)
    # a chain slung round the body, its end swinging loose
    def fit(pts):                                  # pushes the links out until they lie on the skin
        out = []
        for c in pts:
            o = V(c[0], c[1] - .725, 0); o /= np.linalg.norm(o); lo, hi = 0., .7
            for _ in range(22): m = (lo + hi) / 2; lo, hi = (m, hi) if whole((V(0, .725, c[2]) + o * m)[None])[0] < 0 else (lo, m)
            out.append(V(0, .725, c[2]) + o * (lo + .016))
        return out
    loop = fit([V(.3 * np.sin(a), .725 + .3 * np.cos(a), -.14 + .10 * np.sin(a)) for a in np.linspace(0, 2 * np.pi, 41)[:-1]])
    loose = [V(.255 - .012 * i + .02 * np.sin(i), .54 - .047 * i, -.17 - .020 * i) for i in range(8)]
    chain_ = lambda p: np.minimum(chained(p, loop), chained(p, loose))
    def barnacles(p):
        d = FAR(p)
        for c, s in (((.255, .93, .42), 1.), ((.300, .885, .36), .7), ((.215, .965, .35), .6), ((-.265, .90, -.02), .9), ((-.225, .945, -.08), .65), ((-.30, .84, .02), .6), ((.17, .92, -.45), .7), ((.12, .955, -.50), .5)):
            c = V(*c); q = p - c; n = c - V(0, .73, c[2]); n /= np.linalg.norm(n); u = q @ n; r = L(q - u[..., None] * n); d = np.minimum(d, smax(smax(r - .046 * s + .55 * u, np.abs(u) - .036 * s, .006), -(np.maximum(r - .019 * s, .010 - u)), .004))
        return d
    scar = paint(head, lambda p: np.minimum(*[np.maximum(np.abs((p[..., 0] - x) - (p[..., 1] - .86) * .35) - .0085 * np.clip(1 - np.abs(p[..., 1] - .90) * 7, 0, 1), np.where(p[..., 2] > .5, np.abs(p[..., 1] - .90) - .13, 9.)) for x in (-.115, -.070)]), .006)
    B = [("root", None, (0, 0, 0)), ("body", 0, (0, .72, .05)), ("head", 1, (0, .72, .35)), ("arm_l", 1, (.24, .60, .14)), ("arm_r", 1, (-.24, .60, .14)), ("tail_1", 1, (0, .75, -.35)), ("tail_2", 5, (0, .78, -.95)), ("chain", 1, (.255, .54, -.17))]
    def swim(v):
        a = ss(-.55, -.20, v[:, 2]); t2 = 1 - ss(-1.10, -.80, v[:, 2]); h = ss(.30, .52, v[:, 2]); f = ss(.30, .40, np.abs(v[:, 0])) * (v[:, 1] < .66) * (v[:, 2] < .42); s = v[:, 0] > 0
        return {"tail_2": t2, "tail_1": (1 - a) * (1 - t2), "head": h * (1 - f), "arm_l": f * s, "arm_r": f * ~s, "body": np.clip(a - h, 0, 1) * (1 - f)}
    stiff = lambda v: (lambda a, t2: {"tail_2": t2, "tail_1": (1 - a) * (1 - t2), "body": a})(ss(-.55, -.20, v[:, 2]), 1 - ss(-1.10, -.80, v[:, 2]))
    W = ((-.80, .20, -1.30), (.80, 1.42, 1.32)); I = ((-.56, .10, -1.80), (.56, 1.46, .44))
    P = {"skin": (body, *W, .0125, swim), "pale": (pale, (-.78, .24, -1.2), (.78, .80, 1.32), .0105, swim), "gum": (gum, (-.38, .50, .50), (.38, .86, 1.30), .0100, "head"), "teeth": (teeth, (-.34, .48, .50), (.34, .80, 1.32), .0070, "head"), "iron": (iron, *I, .0100, stiff), "hoop": (hoop, (-.08, 1.02, .19), (.08, 1.31, .46), .0065, "body"),
         "rust": (rust, *I, .0085, stiff), "chain": (chain_, (-.42, .14, -.42), (.42, 1.12, .06), .0068, lambda v: (lambda k: {"chain": k, "body": 1 - k})((v[:, 1] < .53) * (v[:, 0] > .10) * (v[:, 2] < -.15) * 1.)), "shell": (barnacles, (-.36, .78, -.58), (.36, 1.04, .49), .0055, stiff), "scar": (scar, (-.22, .74, .6), (.04, 1.06, 1.32), .0055, "head")}
    look = dict(eye=(.196, .855, .050, .050), iris=((150, 24, 24), (255, 186, 60)), ink=(26, 28, 44), lid=((74, 98, 128, 255), .30), tilt=.026, mouth=(.6, "none"), depth=(.55, 1.3))
    make("flukejaw", B, P, (head, (-.290, .290), (.770, .965), look, "head", .007))

ALL = ("letterbill", "bellopus", "barbotter", "boilpup", "terracoil", "flukejaw")
if __name__ == "__main__":
    for n in sys.argv[1:] or ALL: globals()[n]()

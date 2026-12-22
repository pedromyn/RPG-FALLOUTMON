"""Sculpts the ruined, dark versions of monsters: the same animal and object, broken, with another type.
Sodger (Tide, drowned), Cobblekit (Volt, bad luck) and Lamperon (Scrap, rebuilt as a machine) into godot/showcase/<name>_ruined.glb with a face sheet each.
Each one starts from the healthy monster's own parts and changes them.
Usage: python tools/sculpt/ruined.py [sodger] [cobblekit] [lamperon]
"""
import monsters, newcomers
from PIL import Image
from seaside import *

def parts_of(module, name):
    """Runs a healthy monster's script up to the point where it would be written, and returns what it made."""
    got = {}; keep = module.build
    module.build = lambda n, bones, parts, skin, face: got.update(bones=list(bones), parts=dict(parts), skin=skin, face=face)
    try: getattr(module, name)()
    finally: module.build = keep
    return got
def crackle(seed, n, lo, hi, w):
    """The seams between random cells: a web of cracks."""
    S = np.random.default_rng(seed).uniform(lo, hi, (n, 3)).astype(np.float32)
    def f(p): d = np.sort(np.stack([L(p - s) for s in S]), 0); return (d[1] - d[0]) * .5 - w
    return f
def rough(p, a=.012, k=1.): return a * (np.sin(p[..., 0] * 41 * k + 1) * np.sin(p[..., 1] * 37 * k) + .7 * np.sin(p[..., 2] * 47 * k + p[..., 1] * 29 * k))
def holes(*list_):
    """Rough bites: (centre, radius) pairs."""
    def f(p):
        d = FAR(p)
        for c, r in list_: d = np.minimum(d, L(p - V(*c)) - r)
        return d + rough(p)
    return f
def rise_(y): return lambda v: {"head": (v[:, 1] > y) * 1., "body": (v[:, 1] <= y) * 1.}
def cut(part, hole): f, *rest = part; return (lambda p: smax(f(p), -hole(p), .006), *rest)
def bitten(m, hole): v, n, t, *uv = m; ok = (hole(v) > 0)[t].all(1); return (v, n, t[ok], *uv)
def finish(name, m, glare):
    """Builds it and turns the whites of the eyes dark, so that only the iris shines."""
    for k, (f, lo, hi, h, bone) in m["parts"].items():
        if not isinstance(f, tuple): m["parts"][k] = (thin(f, mesh(f, lo, hi, h), .45), lo, hi, h, bone)
    build(name, m["bones"], m["parts"], m["skin"], m["face"]); path = OUT / f"{name}_face.png"; a = np.asarray(Image.open(path)).astype(np.float32)
    H = a.shape[0] // 3; t = np.clip((a[:H, :, :3].min(-1) - 150) / 60, 0, 1)[..., None]; a[:H, :, :3] = a[:H, :, :3] * (1 - t) + np.array(glare, np.float32) * t; Image.fromarray(a.astype(np.uint8)).save(path)

def sodger():
    m = parts_of(monsters, "sodger"); P = m["parts"]; core = m["skin"]["core"]
    torn = holes(((.335, .985, .04), .060), ((.305, .845, .05), .022)); P["ear"] = cut(P["ear"], torn); P["inner"] = cut(P["inner"], torn)
    bib = P["bib"][0]; P["rib"] = (lambda p: smax(bib(p) - .006, np.minimum(np.minimum(*[np.abs(p[..., 1] - y - .030 * np.cos(p[..., 0] * 9)) - .015 for y in (.410, .340)]), np.minimum(np.minimum(*[np.abs(p[..., 1] - y - .030 * np.cos(p[..., 0] * 9)) - .015 for y in (.270, .200)]), np.maximum(np.abs(p[..., 0]) - .014, np.abs(p[..., 1] - .33) - .12))), .006), (-.22, .06, .03), (.22, .54, .31), .0062, "body")
    def talons(p):
        q = sx(p); d = FAR(p)
        for dx in (-.052, 0, .052): d = np.minimum(d, np.minimum(chain(q, [(.165 + dx, .055, .250), (.165 + dx * 1.2, .055, .320), (.165 + dx * 1.3, .010, .372)], [.024, .018, .003], .01), chain(q, [(.318 + dx * .8, .220, .240), (.322 + dx, .165, .305), (.322 + dx * 1.1, .080, .325)], [.024, .018, .003], .01)))
        return d
    rags = holes(((.34, .10, -.26), .085), ((-.30, .06, -.34), .075), ((.05, .03, -.46), .085), ((-.12, .30, -.40), .045), ((.40, .24, -.12), .050), ((-.44, .15, -.05), .075), ((.22, .38, .34), .050))
    for k in ("cloak", "lining", "cape", "hem", "leafvein"): P[k] = cut(P[k], rags)
    for k in ("cap", "stalk", "dot"): P.pop(k)
    P["claws"] = (talons, (-.42, 0, .2), (.42, .26, .39), .0062, "skin")
    # the lawn has drowned: weed hangs over the brow and down the back
    rng = np.random.default_rng(3); T = []
    def skin_at(c, d, off):
        lo, hi = 0., .8
        for _ in range(20): k = (lo + hi) / 2; lo, hi = (k, hi) if core((c + d * k)[None])[0] < off else (lo, k)
        return c + d * lo
    for a, l in ((-.95, .52), (-.62, .24), (-.30, .22), (.12, .19), (.46, .21), (.80, .40), (1.10, .56), (1.55, .42), (2.05, .46), (2.6, .40), (3.15, .46), (3.7, .40), (4.3, .46), (4.75, .44)):
        pts = []
        for k in np.linspace(0, 1, 7): y = 1.0 - k * (l * .93 + .025); r = V(np.sin(a), 0, np.cos(a)); c = V(0, min(max(y, .30), .86), 0); q = skin_at(c, r / np.linalg.norm(r), .080 + .006 * np.sin(k * 5 + a * 5)); pts.append(tuple(map(float, V(q[0] + .016 * np.sin(k * 5 + a * 3), y, q[2]))))
        T.append((pts, [.010, .028, .032, .030, .027, .022, .007]))
    def kelp(p):
        d = FAR(p)
        for pts, r in T:
            near = np.min([np.max(np.abs(p - V(*c)), -1).min() for c in pts])
            if near > .2: continue
            d = np.minimum(d, rope(p, pts, r, .02, 3) + .0035 * np.sin(p[..., 1] * 60 + pts[0][0] * 40))
        return d
    P["kelp"] = (kelp, (-.50, .0, -.50), (.50, 1.08, .44), .0088, "skin")
    knobs = [((.300, .640, -.02), .9), ((.285, .710, -.05), .6), ((-.310, .420, .10), .9), ((-.345, .360, .13), .6), ((.215, .860, .11), .7), ((-.215, .52, .15), .6), ((.32, .37, .14), .7)]
    def shells(p):
        d = FAR(p)
        for c, s in knobs:
            c = V(*c); o = V(0, c[1], 0); n = (c - o) / np.linalg.norm(c - o); c = skin_at(o, n, .0) if c[1] > .5 else c; q = p - c; u = q @ n; r = L(q - u[..., None] * n); d = np.minimum(d, smax(smax(r - .050 * s + .55 * u, np.abs(u) - .038 * s, .006), -np.maximum(r - .020 * s, .010 - u), .004))
        return d
    P["shell"] = (shells, (-.42, .28, -.14), (.42, .94, .24), .0060, "skin")
    f, x, y, look, bone, off = m["face"]; m["face"] = (f, x, y, {**look, "iris": ((20, 150, 170), (120, 255, 236)), "ink": (10, 14, 24), "lid": ((28, 34, 48, 255), .34), "tilt": .022, "cheek": None, "mouth": (.612, "wide"), "fang": (-.050, .050), "grin": .044}, bone, off)
    finish("sodger_ruined", m, (10, 26, 38))

def cobblekit():
    m = parts_of(newcomers, "cobblekit"); P = m["parts"]
    for k in ("stem", "petal", "pollen"): P.pop(k)
    gone = holes(((.265, .935, .0), .200), ((.10, 1.02, -.10), .10), ((-.235, .20, -.13), .095)); lost = holes(((.27, 1.0, 0.), .27))
    stone = P["stone"][0]; china = P["china"][0]
    for k in ("whisker", "patch", "ribbon", "bell", "nail", "pad"): P.pop(k)
    P["stone"] = cut(P["stone"], gone); P["joint"] = cut(P["joint"], lambda p: gone(p) - .004); P["ear"] = cut(P["ear"], lost); P["inner"] = cut(P["inner"], lost); P["moss"] = cut(P["moss"], lambda p: gone(p) - .015); P["carved"] = cut(P["carved"], lambda p: gone(p) - .004); P["gold"] = cut(P["gold"], lambda p: gone(p) - .004)
    web = crackle(11, 30, (-.32, 0, -.28), (.32, .92, .30), .0058); part = lambda p: np.minimum(L(p - V(.24, .72, .08)) - .185, np.minimum(L(p - V(-.20, .20, .0)) - .19, L(p - V(.10, .30, .16)) - .13)) + rough(p, .02)
    clear = lambda p: np.where(p[..., 2] > .12, .078 - np.hypot((np.abs(p[..., 0]) - .132) * .95, (p[..., 1] - .680) * .90), -1.); broken = P["stone"][0]      # keeps the cracks off the eyes
    P["crack"] = (paint(broken, lambda p: np.maximum(np.maximum(web(p), part(p)), clear(p)), .0068), (-.34, .0, -.29), (.34, .92, .31), .0062, "skin")
    P["core"] = (lambda p: smax(np.maximum(stone(p) + .030, gone(p) - .035), -FAR(p), .004) + .012 * np.sin(p[..., 0] * 55) * np.sin(p[..., 1] * 60) * np.sin(p[..., 2] * 50), (-.34, .05, -.29), (.34, .92, .31), .0085, "skin")
    # seven years of it: splinters of a broken mirror hang where the ear was, and stick in its back
    SPL = [((.300, 1.085, .02), .115, .3, .4), ((.410, .960, .05), .080, -.4, -.6), ((.185, 1.200, -.01), .075, .2, 1.1), ((.130, 1.060, .06), .050, .5, 2.2), ((.430, 1.130, -.04), .060, -.5, .1), ((.20, .52, -.27), .110, -.9, .5), ((.07, .60, -.28), .085, -.7, -.3)]
    def mirror(k):
        def f(p):
            d = FAR(p)
            for i, (c, s, a, b) in enumerate(SPL):
                q = tilt(p, c, a, b); x, y = q[..., 0], q[..., 1]; tri = np.maximum.reduce([x * np.cos(t) + y * np.sin(t) - s * w for t, w in ((.2 + i, .30), (2.0 + i * 1.1, .42), (3.6 + i, .26), (5.1 + i * .9, .85))]); d = np.minimum(d, np.maximum(tri + (.010 if k else 0), np.abs(q[..., 2]) - (.0095 if k else .0065)))
            return d
        return f
    P["frame"] = (mirror(0), (.02, .40, -.40), (.54, 1.32, .16), .0050, "shard"); P["mirror"] = (mirror(1), (.02, .40, -.40), (.54, 1.32, .16), .0048, "shard"); m["bones"].append(("shard", 2, (.29, 1.05, 0)))
    KC = V(.030, .190, .285); kc = lambda p: tilt(p, KC, -.22, .16); kyo = glyph("凶", .100); split = lambda q: q[..., 1] * .8 + q[..., 0] * .5 + .012 * (np.abs(((q[..., 0] * 19) % 1) - .5) * 4 - 1)
    oval = lambda q: np.hypot(q[..., 0] / .092, q[..., 1] / .138) * .092 - .092
    halves = lambda p: union(p, lambda r: (lambda q: smax(np.maximum(oval(q), .010 - split(q)), np.abs(q[..., 2]) - .013, .004))(kc(r)), lambda r: (lambda q: smax(np.maximum(oval(q), .004 + split(q)), np.abs(q[..., 2]) - .013, .004))(kc(r - V(-.022, -.012, .012))))
    P["koban"] = (halves, (-.12, .02, .20), (.15, .35, .37), .0052, "body"); P["stamp"] = (lambda p: (lambda q: np.maximum(np.maximum(np.minimum(np.abs(oval(q) + .010) - .0050, kyo(q[..., 0], q[..., 1])), np.abs(q[..., 2] - .013) - .0050), .012 - np.abs(split(q) - .003)))(kc(p)), (-.12, .02, .20), (.15, .35, .37), .0034, "body")
    hs = lambda p: tilt(p, (0, .405, .262), -.12, 0)                      # luck runs out of a horseshoe that hangs open end down
    shoe = lambda p: (lambda q: np.maximum(np.maximum(np.abs(np.hypot(q[..., 0], q[..., 1] * .82) - .052) - .015, np.abs(q[..., 2]) - .010), np.where(q[..., 1] < -.018, .026 - np.abs(q[..., 0]), -9.)))(hs(p))
    P["shoe"] = (shoe, (-.08, .31, .20), (.08, .50, .31), .0042, "body")
    curse = glyph("凶", .085); TG = [((-.120, .835, .258), -.24, .16, .054, .135), ((-.300, .205, .125), -.10, -.05, .044, .105)]
    def tags(k):
        def f(p):
            d = FAR(p)
            for i, (c, a, b, w, h) in enumerate(TG):
                q = tilt(p, c, a, b); bend = q[..., 2] + 1.6 * np.minimum(q[..., 1] - .03, 0) ** 2 * 1.5; e = block(np.stack([q[..., 0], q[..., 1], bend], -1), (0, 0, 0), (w, h, .0055), .002)
                if k: e = np.maximum(np.minimum(curse(q[..., 0], (q[..., 1] - .030)), np.minimum(np.abs(np.abs(q[..., 0]) - w * .80) - .0035, np.maximum(np.abs(q[..., 0]) - .0045 - .02 * (np.abs(((q[..., 1] * 22) % 1) - .5) < .12), np.abs(q[..., 1] + .075) - .035))), np.maximum(np.abs(bend - .003) - .0058, np.abs(q[..., 1]) - h * .93))
                d = np.minimum(d, e)
            return d
        return f
    P["tag"] = (tags(0), (-.42, .06, .02), (.0, 1.00, .36), .0046, rise_(.45)); P["hex"] = (tags(1), (-.42, .06, .02), (.0, 1.00, .36), .0034, rise_(.45))
    def bolts(p):                                  # lightning that jumps between the pieces
        d = FAR(p)
        for pts in ([(.150, .860, .02), (.185, .930, .05), (.160, .965, .03), (.225, 1.030, .04)], [(.290, .800, .08), (.355, .840, .09), (.345, .890, .06), (.390, .930, .06)], [(-.235, .20, -.20), (-.325, .235, -.17), (-.315, .280, -.20), (-.375, .33, -.16)]):
            for a, b, r, s in zip(pts, pts[1:], (.013, .011, .009), (.011, .009, .003)): d = np.minimum(d, cap(p, a, b, r, s))
        return d
    P["spark"] = (bolts, (-.40, .17, -.23), (.42, 1.23, .12), .0048, "skin")
    f, x, y, look, bone, off = m["face"]; m["face"] = (f, x, y, {**look, "iris": ((150, 70, 255), (255, 236, 90)), "pupil": "bolt", "ink": (20, 14, 34), "brow": ((30, 24, 46), .762, .018, .016), "cheek": None, "mouth": (.578, "wide"), "fang": (-.030, .030), "grin": .040}, bone, off)
    finish("cobblekit_ruined", m, (30, 18, 48))

def lamperon():
    """What the ruins built out of a fallen Lamperon: a watchtower on legs. Its face is a searchlight."""
    m = parts_of(newcomers, "lamperon"); old = m["parts"]; P = {}
    N = [(0, 1.10, .14), (0, 1.27, .235), (0, 1.44, .205), (0, 1.62, .100), (0, 1.76, .060), (0, 1.88, .10)]; torso = lambda p: smin(ell(p, (0, 1.05, -.02), (.225, .205, .310)), cap(p, (0, 1.02, -.20), (0, .95, -.44), .120, .060), .10)
    # hull: plates with gaps between them, over a dark frame
    gap = lambda p: np.minimum.reduce([np.abs(p[..., 2] - z - .10 * (p[..., 1] - 1.05)) for z in (.115, -.075, -.265)] + [np.abs(p[..., 1] - .985) + 9 * (p[..., 2] > .115)]) - .0075
    heart = lambda p: np.hypot(p[..., 0], p[..., 1] - 1.045) - .088
    P["frame"] = (lambda p: torso(p) + .020, (-.24, .82, -.52), (.24, 1.27, .32), .0120, "body")
    P["hull"] = (lambda p: smax(smax(np.abs(torso(p) + .004) - .013, -gap(p), .006), -np.maximum(heart(p), .1 - p[..., 2]), .006), (-.26, .80, -.54), (.26, 1.30, .34), .0080, "body")
    P["bezel"] = (lambda p: np.hypot(heart(p) + .004, torso(p) - .002) - .017, (-.12, .92, .16), (.12, 1.17, .34), .0060, "body")
    P["core"] = (lambda p: np.maximum(heart(p) + .012, np.abs(torso(p) + .012) - .012), (-.10, .94, .16), (.10, 1.15, .32), .0060, "body")
    def grille(p): return np.maximum(np.maximum(heart(p) + .008, np.abs(torso(p)) - .008), np.minimum(np.abs(p[..., 1] - 1.045), np.minimum(np.abs(p[..., 1] - 1.085), np.abs(p[..., 1] - 1.005))) - .0065)
    P["grille"] = (grille, (-.10, .94, .16), (.10, 1.15, .33), .0050, "body")
    def rivets(p):
        d = FAR(p); q = sx(p)
        for y, z in ((1.15, .07), (1.15, -.03), (1.15, -.12), (1.13, -.22), (1.03, .07), (.93, .06), (.93, -.03), (.93, -.12)):
            lo, hi = 0., .4
            for _ in range(20): k = (lo + hi) / 2; lo, hi = (k, hi) if torso(V(k, y, z)[None])[0] < 0 else (lo, k)
            d = np.minimum(d, L(q - V(lo + .008, y, z)) - .0125)
        return d
    P["rivet"] = (rivets, (-.25, .88, -.26), (.25, 1.20, .11), .0050, "body")
    # neck: vertebrae on a spring of cables
    Q = np.array(newcomers.smooth(N, 4)); spine = np.gradient(Q, axis=0); spine /= np.linalg.norm(spine, axis=1)[:, None]
    def bones_(p):
        d = FAR(p)
        for i, (c, u) in enumerate(zip(Q[1:-1:2], spine[1:-1:2])): q = p - c.astype(np.float32); y = q @ u.astype(np.float32); r = np.sqrt(np.maximum((q * q).sum(-1) - y * y, 0)); w = .070 - .020 * np.sin(np.pi * i / 9); d = np.minimum(d, smax(r - w, np.abs(y) - .021, .012))
        return d
    P["spine"] = (bones_, (-.12, 1.08, -.06), (.12, 1.92, .34), .0065, "skin"); P["wire"] = (lambda p: rope(p, N, [.034] * 6, .01, 5), (-.06, 1.05, .0), (.06, 1.90, .30), .0070, "skin")
    loose = lambda s, k: (lambda p: rope(p, [(s * .085, 1.13, .10), (s * .125, 1.28, .19 - k), (s * .110, 1.47, .13 - k), (s * .095, 1.66, .035 - k), (s * .070, 1.84, .06)], [.015] * 5, .005, 5))
    P["cable_a"] = (loose(1, .03), (.03, 1.10, -.06), (.16, 1.88, .22), .0055, "skin"); P["cable_b"] = (loose(-1, -.01), (-.16, 1.10, -.04), (-.03, 1.88, .24), .0055, "skin")
    # head: a camera with a searchlight for an eye, and a bill of two blades
    H = lambda p: tilt(p, (0, 1.925, .10), .0, 0)
    P["skull"] = (lambda p: (lambda q: smax(block(q, (0, 0, -.02), (.112, .098, .160), .045), -np.maximum(np.abs(q[..., 2] + .055) - .006, .085 - np.abs(q[..., 0])), .004))(H(p)), (-.14, 1.80, -.10), (.14, 2.05, .27), .0068, "head")
    P["barrel"] = (lambda p: (lambda q, r: np.minimum(np.maximum(np.maximum(r - .098, .080 - r), np.abs(q[..., 2] - .165) - .050), np.maximum(np.maximum(r - .108, .080 - r), np.abs(q[..., 2] - .205) - .014)))(H(p), np.hypot(p[..., 0], p[..., 1] - 1.930)), (-.12, 1.80, .19), (.12, 2.05, .34), .0055, "head")
    P["lens"] = (lambda p: smax(L((p - V(0, 1.930, .150)) * V(1, 1, 1)) - .128, np.hypot(p[..., 0], p[..., 1] - 1.930) - .082, .004), (-.09, 1.84, .18), (.09, 2.02, .29), .0055, "head")
    P["iris"] = (lambda p: np.maximum(np.minimum(np.abs(np.hypot(p[..., 0], p[..., 1] - 1.930) - .046) - .0065, np.hypot(p[..., 0], p[..., 1] - 1.930) - .019), np.abs(L(p - V(0, 1.930, .150)) - .130) - .005), (-.06, 1.87, .24), (.06, 1.99, .30), .0042, "head")
    P["hood"] = (lambda p: (lambda q, r: np.maximum(np.maximum(np.abs(r - .114) - .009, np.abs(q[..., 2] - .195) - .095), -.010 - q[..., 1] + .45 * (q[..., 2] - .10)))(H(p), np.hypot(p[..., 0], p[..., 1] - 1.930)), (-.14, 1.90, .19), (.14, 2.07, .40), .0055, "head")
    blade = lambda q, s: np.maximum(np.maximum(np.abs(q[..., 0]) - .052 * (1 - np.clip((q[..., 2] - .10) / .52, 0, 1)) - .003, np.abs(q[..., 1] - s * .016) - .015 * (1 - .6 * np.clip(q[..., 2] / .6, 0, 1))), np.maximum(.06 - q[..., 2], q[..., 2] - .62))
    P["bill"] = (lambda p: np.minimum(blade(tilt(p, (0, 1.822, .10), .07, 0), 1), blade(tilt(p, (0, 1.805, .10), .27, 0), -1)), (-.07, 1.56, .12), (.07, 1.90, .74), .0058, "head")
    P["hinge"] = (lambda p: np.minimum(np.maximum(np.hypot(p[..., 1] - 1.825, p[..., 2] - .16) - .044, np.abs(p[..., 0]) - .080), np.minimum(cap(p, (.085, 2.0, .0), (.130, 2.22, -.05), .008, .006), L(p - V(.130, 2.225, -.05)) - .019)), (-.09, 1.77, .08), (.16, 2.26, .22), .0055, "head")
    # the lamp it used to carry: crooked, one pane left, red
    crook = lambda p: tilt(p, (0, 2.03, .06), .10, -.34) + V(0, 2.03, .06); bite = holes(((.10, 2.40, .14), .100), ((-.12, 2.15, .15), .040))
    for k, n, h in (("iron", "iron", .0052), ("pane", "pane", .0065), ("lamp", "lamp", .0055)): f = old[n][0]; P[k] = ((lambda f: lambda p: smax(f(crook(p)), -bite(p), .003) if f is not old["lamp"][0] else f(crook(p)))(f), (-.30, 1.97, -.16), (.30, 2.54, .26), h, "head")
    # wings: a hazard plate on the shoulder over five steel blades
    W = lambda p: (lambda q: np.stack([q[..., 0], *turn(q[..., 1] - 1.10, q[..., 2] + .02, -.30)], -1))(sx(p))
    plate = lambda p: (lambda q: smax(np.abs(ell(q, (.120, 0, -.02), (.165, .150, .215))) - .012, .195 - q[..., 0], .008))(W(p))
    P["guard"] = (plate, (-.32, .88, -.30), (.32, 1.32, .26), .0072, "arm_"); P["stripe"] = (lambda p: np.maximum(np.abs(plate(p)) - .0045, (lambda q: np.maximum(np.abs(((q[..., 2] * 7.5 + q[..., 1] * 6) % 1) - .5) * .10 - .024, np.abs(q[..., 1]) - .115))(W(p))), (-.33, .86, -.32), (.33, 1.34, .28), .0055, "arm_")
    def blades(p):
        d = FAR(p); q = sx(p)
        for i in range(5):
            a = -.12 - .16 * i; l = .62 - .045 * i; y, z = turn(q[..., 1] - 1.12 + .035 * i, q[..., 2] + .06, a); u = np.clip(-z / l, 0, 1); d = np.minimum(d, np.maximum(np.maximum(np.abs(y + .02 * u) - .040 * (1 - u ** 3), np.abs(q[..., 0] - .262 + .012 * i - .05 * u) - .0075), np.maximum(z, -z - l)) * .9)
        return d
    P["blade"] = (blades, (-.34, .62, -.76), (.34, 1.20, .0), .0068, "arm_"); P["pivot"] = (lambda p: (lambda q: smax(np.hypot(q[..., 1] - 1.10, q[..., 2] + .02) - .052, np.abs(q[..., 0] - .292) - .020, .008))(sx(p)), (-.32, 1.04, -.08), (.32, 1.16, .04), .0055, "arm_")
    # what is left of the tail
    smash = holes(((-.62, 1.12, -.42), .34), ((-.42, 1.62, -.50), .17), ((.16, 1.86, -.55), .20), ((.72, 1.30, -.42), .15), ((.36, 1.40, -.50), .10)); shards = crackle(9, 60, (-.95, .85, -.6), (.95, 1.95, -.2), .009)
    P["lead"] = cut(old["lead"], smash)
    for k in ("amber", "teal", "rose", "eyes"): f = old[k][0]; P[k] = ((lambda f: lambda p: np.maximum(np.maximum(f(p), .030 - smash(p)), -shards(p) if f is not old["eyes"][0] else -9.))(f), *old[k][1:])
    # legs: pistons
    def sleeve(p):
        q = sx(p); d = np.minimum(cap(q, (.085, .93, -.02), (.088, .66, -.05), .040, .034), cap(q, (.090, .42, -.035), (.092, .22, -.010), .032, .028))
        for y, z in ((.66, -.05), (.24, -.012)): d = np.minimum(d, smax(np.hypot(q[..., 0] - .089, q[..., 2] - z) - .042, np.abs(q[..., 1] - y) - .014, .006))
        return d
    P["sleeve"] = (sleeve, (-.15, .16, -.12), (.15, .99, .05), .0065, "leg_"); P["rod"] = (lambda p: (lambda q: np.minimum(chain(q, [(.088, .70, -.05), (.090, .52, -.075), (.091, .40, -.035), (.092, .08, .0)], [.019] * 4, .004), cap(q, (.128, .88, -.03), (.118, .46, -.030), .009)))(sx(p)), (-.15, .05, -.11), (.15, .92, .03), .0058, "leg_")
    P["knee"] = (lambda p: (lambda q: smax(np.hypot(q[..., 1] - .52, q[..., 2] + .075) - .050, np.abs(q[..., 0] - .090) - .036, .008))(sx(p)), (-.14, .46, -.14), (.14, .58, -.01), .0055, "leg_")
    def feet(p):
        q = sx(p); d = smax(np.hypot(q[..., 0] - .092, q[..., 2]) - .042, np.abs(q[..., 1] - .070) - .022, .008)
        for a in (-.6, 0., .6, np.pi): s, c = np.sin(a), np.cos(a); l = .17 if a < 3 else .10; d = np.minimum(d, chain(q, [(.092, .062, 0), (.092 + l * .6 * s, .055, l * .6 * c), (.092 + l * s, .008, l * c)], [.022, .019, .006], .004))
        return d
    P["foot"] = (feet, (-.24, -.002, -.13), (.24, .11, .21), .0058, "leg_")
    for k, (f, lo, hi, h, b) in P.items():
        if b == "skin": P[k] = (f, lo, hi, h, rise(1.28, 1.76))
    make("lamperon_ruined", m["bones"], P)

if __name__ == "__main__":
    for n in sys.argv[1:] or ("sodger", "cobblekit", "lamperon"): globals()[n]()

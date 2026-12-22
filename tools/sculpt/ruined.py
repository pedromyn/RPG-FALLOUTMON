"""Sculpts the ruined, dark versions of monsters: the same animal and object, broken, with another type.
Tinhorn (Ember, burnt), Sodger (Tide, drowned) and Cobblekit (Volt, shattered) into godot/showcase/<name>_ruined.glb with a face sheet each.
Each one starts from the healthy monster's own parts and changes them.
Usage: python tools/sculpt/ruined.py [tinhorn] [sodger] [cobblekit]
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
def cut(part, hole): f, *rest = part; return (lambda p: smax(f(p), -hole(p), .006), *rest)
def bitten(m, hole): v, n, t, *uv = m; ok = (hole(v) > 0)[t].all(1); return (v, n, t[ok], *uv)
def finish(name, m, glare):
    """Builds it and turns the whites of the eyes dark, so that only the iris shines."""
    for k, (f, lo, hi, h, bone) in m["parts"].items():
        if not isinstance(f, tuple): m["parts"][k] = (thin(f, mesh(f, lo, hi, h), .45), lo, hi, h, bone)
    build(name, m["bones"], m["parts"], m["skin"], m["face"]); path = OUT / f"{name}_face.png"; a = np.asarray(Image.open(path)).astype(np.float32)
    H = a.shape[0] // 3; t = np.clip((a[:H, :, :3].min(-1) - 150) / 60, 0, 1)[..., None]; a[:H, :, :3] = a[:H, :, :3] * (1 - t) + np.array(glare, np.float32) * t; Image.fromarray(a.astype(np.uint8)).save(path)

def tinhorn():
    m = parts_of(monsters, "tinhorn"); P = m["parts"]; can = lambda p: np.hypot(p[..., 0], p[..., 2])
    H = holes(((.17, .40, .25), .105), ((-.27, .24, .12), .085), ((-.12, .56, .27), .070), ((-.20, .42, -.22), .110), ((.27, .54, -.10), .080), ((.10, .20, -.27), .070))
    head = P["beetle"][0]; snap = lambda p: np.maximum(.050 + p[..., 0], 1.315 - p[..., 1] - .5 * (p[..., 0] + .13)) + rough(p, .012, 1.6)       # one prong of the horn is gone
    P["beetle"] = (lambda p: smax(head(p), -snap(p), .004), *P["beetle"][1:]); P["tin"] = cut(P["tin"], H); lf = P["lid"][0]; P["lid"] = (lambda p: smax(lf(p), -(np.minimum(L(p - V(.24, 1.08, -.33)) - .20, L(p - V(-.27, .90, -.33)) - .09) + rough(p, .014)), .004), *P["lid"][1:])
    P["label"] = (bitten(P["label"][0], lambda v: H(v) - .012), *P["label"][1:]); web = crackle(5, 26, (-.30, .58, -.25), (.30, 1.45, .45), .0052); beetle = P["beetle"][0]
    P["crack"] = (paint(beetle, lambda p: np.maximum(web(p), np.where(p[..., 1] > 1.0, -1., np.maximum(.885 + .05 * np.sin(p[..., 0] * 30) - p[..., 1], -9.))), .006), (-.30, .60, -.23), (.30, 1.49, .43), .0066, "head")
    tin = P["tin"][0]; P["rust"] = (paint(tin, lambda p: .010 - .060 * (np.sin(p[..., 0] * 17 + 1) * np.sin(p[..., 1] * 23) + .6 * np.sin(p[..., 2] * 21 + p[..., 1] * 15)), .005), (-.31, .10, -.31), (.31, .64, .31), .0085, "body")
    P["core"] = (lambda p: smax(can(p) - .215 - .020 * np.sin(p[..., 1] * 40 + np.arctan2(p[..., 0], p[..., 2]) * 3), np.abs(p[..., 1] - .36) - .20, .03), (-.26, .14, -.26), (.26, .58, .26), .0130, "body")
    def flames(k, w, out=0.):                              # fire that licks out of the holes and over the rim
        def f(p):
            d = FAR(p)
            for i, (a, y, h, r) in enumerate(((.62, .40, .19, .27), (-1.15, .27, .20, .27), (2.45, .60, .42, .22), (3.55, .60, .54, .20), (-2.0, .60, .36, .23), (1.62, .57, .34, .24), (-.40, .54, .11, .27))):
                o = V(np.sin(a), 0, np.cos(a)); s = V(np.cos(a), 0, -np.sin(a)) * (-1) ** i; b = o * (r + out) + V(0, y, 0); d = np.minimum(d, rope(p, [b, b + o * .035 + V(0, h * .35, 0) * k, b + o * .045 + s * .030 + V(0, h * .7, 0) * k, b + o * .030 - s * .010 + V(0, h, 0) * k], [.062 * w, .052 * w, .028 * w, .004], .01, 4))
            return d
        return f
    P["flame"] = (flames(1, 1), (-.42, .20, -.42), (.42, 1.20, .42), .0095, "body"); P["tongue"] = (lambda p: flames(.62, .55, .034)(p), (-.44, .22, -.44), (.44, .95, .44), .0085, "body")
    f, x, y, look, bone, off = m["face"]; m["face"] = (beetle, x, y, {**look, "iris": ((255, 70, 10), (255, 214, 70)), "ink": (18, 8, 14), "brow": ((14, 8, 14), .880, .026, .026), "cheek": None, "mouth": (.708, "wide"), "fang": (-.036, .036), "grin": .044}, bone, off)
    finish("tinhorn_ruined", m, (36, 12, 18))
    im = np.asarray(Image.open(OUT / "tinhorn_label.png").convert("RGBA")).astype(np.float32).copy(); h, w = im.shape[:2]; yy, xx = np.mgrid[0:h, 0:w]; u = xx / w * 2 * np.pi; n = np.sin(u * 5 + 1) + .7 * np.sin(u * 11 + yy / 40) + .5 * np.sin(u * 23 - yy / 23) + .3 * np.sin(u * 51 + yy / 9)
    burn = np.clip((np.minimum(yy, h - yy) / h * 3.6 + n * .28 - .10), 0, 1.2); im[..., :3] *= (np.clip(burn * 1.1, .10, .72) * np.array([1, .86, .80])[:, None, None]).transpose(1, 2, 0); im[..., 3] = np.where(burn < .16, 0, 255); Image.fromarray(im.astype(np.uint8)).save(OUT / "tinhorn_ruined_label.png")

def sodger():
    m = parts_of(monsters, "sodger"); P = m["parts"]; core = m["skin"]["core"]
    torn = holes(((.335, .985, .04), .060), ((.305, .845, .05), .022)); P["ear"] = cut(P["ear"], torn); P["inner"] = cut(P["inner"], torn)
    bib = P["bib"][0]; P["rib"] = (lambda p: smax(bib(p) - .006, np.minimum(np.minimum(*[np.abs(p[..., 1] - y - .030 * np.cos(p[..., 0] * 9)) - .015 for y in (.410, .340)]), np.minimum(np.minimum(*[np.abs(p[..., 1] - y - .030 * np.cos(p[..., 0] * 9)) - .015 for y in (.270, .200)]), np.maximum(np.abs(p[..., 0]) - .014, np.abs(p[..., 1] - .33) - .12))), .006), (-.22, .06, .03), (.22, .54, .31), .0062, "body")
    def talons(p):
        q = sx(p); d = FAR(p)
        for dx in (-.052, 0, .052): d = np.minimum(d, np.minimum(chain(q, [(.165 + dx, .055, .250), (.165 + dx * 1.2, .055, .320), (.165 + dx * 1.3, .010, .372)], [.024, .018, .003], .01), chain(q, [(.318 + dx * .8, .220, .240), (.322 + dx, .165, .305), (.322 + dx * 1.1, .080, .325)], [.024, .018, .003], .01)))
        return d
    P["claws"] = (talons, (-.42, 0, .2), (.42, .26, .39), .0062, "skin")
    # the lawn has drowned: weed hangs over the brow and down the back
    rng = np.random.default_rng(3); T = []
    def skin_at(c, d, off):
        lo, hi = 0., .8
        for _ in range(20): k = (lo + hi) / 2; lo, hi = (k, hi) if core((c + d * k)[None])[0] < off else (lo, k)
        return c + d * lo
    for a, l in ((-.95, .80), (-.62, .24), (-.30, .22), (.12, .19), (.46, .21), (.80, .40), (1.10, .86), (1.55, .95), (2.05, 1.0), (2.45, .9), (2.8, 1.0), (3.15, .92), (3.5, 1.0), (3.9, .95), (4.3, 1.0), (4.75, .90)):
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
    stone = P["stone"][0]; P["stone"] = cut(P["stone"], gone); P["ear"] = cut(P["ear"], lost); P["inner"] = cut(P["inner"], lost); P["moss"] = cut(P["moss"], lambda p: gone(p) - .015); P["carved"] = cut(P["carved"], lambda p: gone(p) - .004); P["gold"] = cut(P["gold"], lambda p: gone(p) - .004)
    web = crackle(11, 30, (-.32, 0, -.28), (.32, .92, .30), .0058); part = lambda p: np.minimum(L(p - V(.24, .72, .08)) - .185, np.minimum(L(p - V(-.20, .20, .0)) - .19, L(p - V(.10, .30, .16)) - .13)) + rough(p, .02)
    clear = lambda p: np.where(p[..., 2] > .12, .078 - np.hypot((np.abs(p[..., 0]) - .132) * .95, (p[..., 1] - .680) * .90), -1.); broken = P["stone"][0]      # keeps the cracks off the eyes
    P["crack"] = (paint(broken, lambda p: np.maximum(np.maximum(web(p), part(p)), clear(p)), .0068), (-.34, .0, -.29), (.34, .92, .31), .0062, "skin")
    P["core"] = (lambda p: smax(np.maximum(stone(p) + .030, gone(p) - .035), -FAR(p), .004) + .012 * np.sin(p[..., 0] * 55) * np.sin(p[..., 1] * 60) * np.sin(p[..., 2] * 50), (-.34, .05, -.29), (.34, .92, .31), .0085, "skin")
    def rubble(p):                                 # pieces of the ear and brow that never fell
        d = FAR(p)
        for c, h, a, b in (((.300, 1.090, .010), (.055, .075, .036), .3, .5), ((.395, .960, .040), (.042, .034, .036), .8, -.4), ((.200, 1.215, -.02), (.034, .040, .028), -.4, .9), ((.140, 1.075, .050), (.026, .022, .024), .5, .2), ((.420, 1.120, -.05), (.024, .028, .022), 1.1, .3)):
            q = tilt(p, c, a, b); d = np.minimum(d, smax(block(q, (0, 0, 0), h, .010), (np.abs(q) @ V(.62, .62, .48)) - sum(h) * .43, .006))
        return d
    P["shard"] = (rubble, (.08, .88, -.11), (.48, 1.29, .12), .0062, "shard"); m["bones"].append(("shard", 2, (.29, 1.05, 0)))
    def bolts(p):                                  # lightning that jumps between the pieces
        d = FAR(p)
        for pts in ([(.150, .860, .02), (.185, .930, .05), (.160, .965, .03), (.225, 1.030, .04)], [(.300, 1.150, .02), (.265, 1.165, .04), (.285, 1.195, .02), (.225, 1.205, .0)], [(.290, .800, .08), (.355, .840, .09), (.345, .890, .06), (.390, .930, .06)], [(-.235, .20, -.20), (-.325, .235, -.17), (-.315, .280, -.20), (-.375, .33, -.16)]):
            for a, b, r, s in zip(pts, pts[1:], (.013, .011, .009), (.011, .009, .003)): d = np.minimum(d, cap(p, a, b, r, s))
        return d
    P["spark"] = (bolts, (-.40, .17, -.23), (.42, 1.23, .12), .0048, "skin")
    f, x, y, look, bone, off = m["face"]; m["face"] = (f, x, y, {**look, "iris": ((150, 70, 255), (255, 236, 90)), "pupil": "bolt", "ink": (20, 14, 34), "brow": ((30, 24, 46), .762, .018, .016), "cheek": None, "mouth": (.588, "wide"), "fang": (-.030, .030), "grin": .040}, bone, off)
    finish("cobblekit_ruined", m, (30, 18, 48))

if __name__ == "__main__":
    for n in sys.argv[1:] or ("tinhorn", "sodger", "cobblekit"): globals()[n]()

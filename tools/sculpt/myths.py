"""Sculpts monsters that come from folklore, each with a twist of its own, into godot/showcase/<name>.glb with a face sheet:
Boitawake (Boitata, Brazil), Umisento (Umibozu, Japan) and Shenmira (Shen, China).
Usage: python tools/sculpt/myths.py [name ...]
"""
import sys
from kilnip import locks
from seaside import *

def dots(L_):
    """Many small balls: (centre, radius)."""
    def f(p):
        d = FAR(p)
        for c, r in L_: d = np.minimum(d, L(p - V(*c)) - r)
        return d
    return f
def unit(*a): a = V(*a); return a / np.linalg.norm(a)

# ---- Boitawake: the fire serpent that ate too many eyes, and none of them will close ---
def boitawake():
    # tail to neck: two loops on a pillow, then up
    K = np.linspace(0, 1, 19); A = -1.15 * np.pi + 4.15 * np.pi * K; RR = np.interp(K, [0, .08, .5, 1], [.66, .55, .43, .25]); Y = np.interp(K, [0, .05, .12, .45, 1], [.60, .42, .335, .345, .66])
    PTS = [(float(r * np.sin(a)), float(y), float(r * np.cos(a))) for a, r, y in zip(A, RR, Y)] + [(0, .86, -.25), (0, 1.05, -.17), (0, 1.22, -.04), (0, 1.35, .08)]
    RAD = np.interp(np.arange(len(PTS)), [0, 3, 7, 14, 19, 22], [.020, .085, .140, .155, .140, .115]); path = smooth(PTS, 4); prad = np.interp(np.linspace(0, 1, len(path)), np.linspace(0, 1, len(PTS)), RAD)
    skin = lambda p: chain(p, path, prad.tolist(), .012); core = lambda p: chain(p, path, (prad * .36 + .012 * np.sin(np.arange(len(path)) * 1.9)).tolist(), .02)
    head = lambda p: smin(smin(ell(p, (0, 1.44, .15), (.215, .170, .215)), ell(p, (0, 1.375, .320), (.150, .092, .140)), .07), ell(sx(p), (.110, 1.375, .200), (.110, .090, .120)), .05)
    def flat(p): q = p.copy(); q[..., 2] = q[..., 2] - .75 * q[..., 0] ** 2; return q
    hood = lambda p: smin(head(p), smax(ell(flat(p), (0, 1.17, -.035), (.390, .330, .085)), p[..., 1] - 1.44, .03) * .9, .05)
    hood = (lambda f: lambda p: smin(f(p), chain(p, [(0, .99, -.205), (0, 1.10, -.140), (0, 1.24, -.03), (0, 1.36, .08)], [.158, .160, .150, .13], .02), .09))(hood)
    belly = lambda p: np.maximum.reduce([np.abs(hood(p)) - .007, np.abs(p[..., 0]) - .115 - .10 * np.clip(p[..., 1] - 1.0, 0, .2), np.abs(((p[..., 1] / .062) % 1) - .5) * .062 - .023, p[..., 1] - 1.30, .02 - p[..., 2]])
    muzzle = lambda p: np.maximum(np.abs(hood(p)) - .006, np.maximum(p[..., 1] - 1.357 - .25 * np.clip(.36 - p[..., 2], 0, 1), .10 - p[..., 2]) + np.where(p[..., 1] < 1.28, 9., 0))
    nos = lambda p: ell(sx(p), (.038, 1.402, .452), (.011, .008, .012)); fang = lambda p: cap(sx(p), (.075, 1.345, .405), (.078, 1.270, .415), .019, .003)
    smile = lambda p: np.maximum(np.abs(hood(p)) - .009, np.maximum(np.abs(p[..., 1] - 1.352 - .22 * np.clip(.40 - p[..., 2], 0, 1)) - .0055, .24 - p[..., 2]))
    horns = lambda p: rope(sx(p), [(.165, 1.530, .080), (.270, 1.560, .070), (.330, 1.640, .090), (.315, 1.745, .125)], [.048, .042, .028, .004], .01, 5)
    # a nightcap with a flame for a bobble
    CP = [(0, 1.565, .095), (.015, 1.700, .040), (.100, 1.835, -.010), (.250, 1.850, -.010), (.355, 1.740, .020), (.385, 1.620, .040)]; CR = [.150, .125, .095, .068, .046, .034]
    cap_ = lambda p: rope(p, CP, CR, .02, 5); capstripe = lambda p: (lambda s: np.maximum(np.abs(cap_(p)) - .006, np.abs((s % 1) - .5) * .09 - .022))((p[..., 1] * .75 - p[..., 0] * .85 + (p[..., 0] > .24) * 0) / .09)
    cuff = lambda p: (lambda q: np.hypot((np.hypot(q[..., 0], q[..., 2]) - .158) * .95, q[..., 1]) - .040 + .006 * np.cos(np.arctan2(q[..., 0], q[..., 2]) * 22))(tilt(p, (0, 1.572, .100), .28))
    bob = locks([((.385, 1.635, .04), (.400, 1.530, .045), (.360, 1.400, .05), .050), ((.385, 1.62, .04), (.450, 1.560, .04), (.470, 1.470, .03), .034), ((.385, 1.62, .04), (.330, 1.560, .06), (.300, 1.490, .07), .030)])
    # flames down its back and at the tail's tip
    rng = np.random.default_rng(5); FL = []
    for i, (y, z, l) in enumerate(((1.46, -.03, .26), (1.36, -.09, .32), (1.24, -.13, .36), (1.10, -.20, .36), (.95, -.28, .34), (.82, -.34, .28))):
        for s in (-1, 0, 1): x = s * .085; k = l * (1 - .25 * abs(s)) * rng.uniform(.85, 1.15); FL.append(((x, y, z + .02), (x * 1.7, y + k * .15, z - k * .62), (x * 2.1, y + k * .72, z - k * .85), .055 - .008 * abs(s)))
    e = V(*PTS[0]); TF = [(tuple(e - V(0, .03, 0)), tuple(e + V(.02 * s, .09, .02)), tuple(e + V(.07 * s, .25 - .06 * abs(s), .03 * s)), .046 - .012 * abs(s)) for s in (-1, 0, 1)]
    # the eyes it swallowed: each looks somewhere else
    EY = []
    for i, k in enumerate((17, 21, 25, 29, 33, 37, 41, 45, 49, 53, 57, 61, 65, 69)):
        c = V(*path[k]); o = unit(c[0], 0, c[2]); up = (.55, -.05, .35, .15)[i % 4]; n = unit(o[0], up, o[2]); s = (.066, .046, .078, .054, .040)[i % 5]; EY.append((c + n * (prad[k] - s * .62), s, unit(*(n + V(*rng.uniform(-.38, .38, 3)))), i % 3))
    EY += [(V(0, .90, -.235) + V(0, 0, .095 - .0), .040, unit(.2, .2, 1), 1)]
    HE = [(V(m * .235, 1.150, .062), .062, unit(m * .25 + .22, .10, 1), 2 if m > 0 else 0) for m in (-1, 1)]; ALL = EY + HE
    def orb(kind):
        def f(p):
            d = FAR(p)
            for c, s, n, hue in ALL:
                q = p - c; r = L(q)
                if kind == "white": d = np.minimum(d, r - s)
                elif kind == "pupil": d = np.minimum(d, np.maximum(r - s - .0055, s * .915 - q @ n))
                elif hue == kind: d = np.minimum(d, np.maximum(r - s - .0030, s * .700 - q @ n))
            return d
        return f
    lids = lambda p: np.minimum.reduce([np.maximum(np.abs(L(p - c) - s - .010) - .009, (p - c) @ unit(0, -1, .55) + s * .15) for c, s, n, _ in HE])
    # the pillow
    def pillow(p): x, z = np.abs(p[..., 0]) / .66, np.abs(p[..., 2]) / .60; r = (x ** 3.2 + z ** 3.2) ** (1 / 3.2); return (np.abs(p[..., 1] - .115) - .115 * np.sqrt(np.clip(1 - r ** 2.6, 0, 1)) + .16 * np.clip(r - .97, 0, 1) - .006 * np.sin(p[..., 0] * 11) * np.sin(p[..., 2] * 12)) * .62
    patch_ = lambda p: np.maximum(np.abs(pillow(p)) - .006, np.maximum(np.abs(((p[..., 0] + p[..., 2]) / .21) % 1 - .5) * .15 - .030, -p[..., 1] + .02))
    piping = lambda p: (lambda x, z: np.hypot(((x ** 3.2 + z ** 3.2) ** (1 / 3.2) - 1) * .60, p[..., 1] - .115) - .016)(np.abs(p[..., 0]) / .66, np.abs(p[..., 2]) / .60)
    def tassel(p): q = np.stack([np.abs(p[..., 0]), p[..., 1], np.abs(p[..., 2])], -1); return np.minimum(L(q - V(.545, .110, .495)) - .034, smax(cap(q, (.550, .10, .500), (.620, .035, .565), .022, .048) - .005 * np.sin(q[..., 0] * 160), .012 - q[..., 1], .01))
    B = [("root", None, (0, 0, 0)), ("body", 0, (0, .30, 0)), ("neck", 1, (0, .82, -.25)), ("head", 2, (0, 1.28, .02)), ("nightcap", 3, (.03, 1.70, .04)), ("tail_1", 1, PTS[2])]
    def coil(v):
        n = ss(.72, 1.0, v[:, 1]) * (L((v - V(0, 0, -.12)) * V(1, 0, 1)) < .42); h = ss(1.08, 1.30, v[:, 1]) * n; t = (1 - ss(.02, .14, L(v - V(*PTS[0])) - .22)) * (1 - n); return {"head": h, "neck": n - h, "tail_1": t, "body": 1 - n - t}
    C = ((-.62, .15, -.62), (.66, 1.42, .62)); H = ((-.42, .80, -.40), (.42, 1.64, .48)); U = ((-.18, .80, -.72), (.18, 1.80, .10))
    hs = lambda v: (lambda h: {"head": h, "neck": 1 - h})(ss(1.02, 1.28, v[:, 1])); far = (-.80, .20, -.75), (.80, .95, .75)
    P = {"hide": (skin, (-.75, .15, -.75), (.75, 1.42, .75), .0125, coil), "blaze": (core, (-.70, .20, -.70), (.70, 1.36, .70), .0120, coil), "hood": (hood, *H, .0080, hs), "belly": (belly, *H, .0065, hs), "muzzle": (muzzle, *H, .0065, "head"), "smile": (smile, (-.25, 1.30, .2), (.25, 1.46, .48), .0050, "head"), "nostril": (nos, (-.06, 1.38, .42), (.06, 1.42, .48), .0040, "head"), "fang": (fang, (-.11, 1.25, .37), (.11, 1.37, .44), .0050, "head"), "horn": (horns, (-.38, 1.46, .01), (.38, 1.77, .17), .0070, "head"),
         "cap": (cap_, (-.18, 1.50, -.14), (.46, 1.96, .27), .0080, lambda v: (lambda h: {"nightcap": h, "head": 1 - h})(ss(1.62, 1.78, v[:, 1] + np.clip(v[:, 0] - .15, 0, .4) * 1.5))), "capstripe": (capstripe, (-.18, 1.56, -.14), (.46, 1.96, .27), .0065, lambda v: (lambda h: {"nightcap": h, "head": 1 - h})(ss(1.62, 1.78, v[:, 1] + np.clip(v[:, 0] - .15, 0, .4) * 1.5))), "cuff": (cuff, (-.22, 1.46, -.12), (.22, 1.68, .32), .0065, "head"), "blaze_b": (bob, (.24, 1.36, -.03), (.52, 1.70, .13), .0070, "nightcap"),
         "blaze_c": (locks(FL), (-.30, .74, -.78), (.30, 1.78, .02), .0100, hs), "blaze_d": (locks(TF), tuple(e - V(.16, .10, .14)), tuple(e + V(.18, .30, .16)), .0075, "tail_1"),
         "orb": (orb("white"), (-.62, .20, -.62), (.62, 1.24, .62), .0085, coil), "iris_a": (orb(0), (-.62, .20, -.62), (.62, 1.24, .62), .0075, coil), "iris_b": (orb(1), (-.62, .20, -.62), (.62, 1.24, .62), .0075, coil), "iris_c": (orb(2), (-.62, .20, -.62), (.62, 1.24, .62), .0075, coil), "pupil": (orb("pupil"), (-.62, .20, -.62), (.62, 1.24, .62), .0068, coil), "lid": (lids, (-.34, 1.05, -.03), (.34, 1.25, .16), .0060, "head"),
         "pillow": (pillow, (-.70, -.02, -.64), (.70, .26, .64), .0110, "root"), "patch": (patch_, (-.70, .02, -.64), (.70, .26, .64), .0085, "root"), "piping": (piping, (-.70, .08, -.64), (.70, .15, .64), .0075, "root"), "tassel": (tassel, (-.70, -.01, -.64), (.70, .16, .64), .0070, "root")}
    look = dict(eye=(.098, 1.448, .056, .060), iris=((206, 60, 20), (255, 206, 80)), ink=(40, 18, 34), lid=((96, 44, 84, 255), .16), tilt=-.012, bag=(118, 58, 112), mouth=(1., "none"), depth=(.15, .50))
    make("boitawake", B, P, (hood, (-.165, .165), (1.362, 1.522), look, "head", .005), .40)

# ---- Umisento: the black giant from the sea, who now keeps a bathhouse and pours the sea from a ladle ---
def umisento():
    body = lambda p: smin(smin(ell(p, (0, .56, 0), (.610, .600, .520)), ell(p, (0, 1.27, .03), (.415, .400, .375)), .30), ell(p, (0, .06, 0), (.820, .150, .720)), .22)
    HR, HL = (-.800, 1.245, .400), (.800, .560, .360)
    arms = lambda p: np.minimum(smin(chain(p, [(-.42, .98, .02), (-.72, .90, .16), (-.82, 1.10, .34)], [.170, .150, .115], .06), ell(p, HR, (.125, .115, .120)), .06), smin(chain(p, [(.42, .96, .02), (.74, .82, .10), (.90, .60, .26)], [.170, .150, .120], .06), ell(p, HL, (.120, .115, .120)), .06))
    hide = lambda p: smax(smin(body(p), arms(p), .10), .012 - p[..., 1], .02)
    rng = np.random.default_rng(8); S = []                                       # lights of the deep sea under its skin
    while len(S) < 90:
        a, y = rng.uniform(-np.pi, np.pi), rng.uniform(.10, 1.62)
        if abs(a) < 1.0 and y > .42: continue
        S.append((np.sin(a), y, np.cos(a), rng.choice([.008, .011, .017], p=[.5, .35, .15])))
    def stars(p):
        u = np.arctan2(p[..., 0], p[..., 2]); r = np.hypot(p[..., 0], p[..., 2]); d = FAR(p)
        for x, y, z, s in S: d = np.minimum(d, np.hypot(((u - np.arctan2(x, z) + np.pi) % (2 * np.pi) - np.pi) * r, p[..., 1] - y) - s)
        return np.maximum(np.abs(hide(p)) - .008, d)
    # a short bathhouse coat, open in front
    slit = lambda p: np.where(p[..., 2] > 0, .200 + .10 * np.clip(.9 - p[..., 1], 0, 1) - np.abs(p[..., 0]), -9.)
    sleeve = lambda p: np.minimum(cap(p, (-.40, .98, .02), (-.73, .92, .17), .205, .215), cap(p, (.40, .96, .02), (.76, .81, .11), .205, .215)); inside = lambda p: smin(body(p), arms(p), .10)
    ends = lambda p: np.maximum(-(p - V(-.70, .93, .15)) @ unit(.93, .10, -.42) , (p - V(.73, .82, .10)) @ unit(.90, -.42, .12))
    shape_ = lambda p: smin(np.where(p[..., 1] > .0, body(p) - .030, 9.), smax(sleeve(p), ends(p), .02), .06)
    coat = lambda p: smax(smax(smax(shape_(p), -(shape_(p) + .026), .004), np.maximum(p[..., 1] - 1.075 + .10 * np.clip(p[..., 2], 0, 1), .40 + .012 * np.sin(np.arctan2(p[..., 0], p[..., 2]) * 7) - p[..., 1]), .01), slit(p), .01)
    collar = lambda p: smax(np.maximum(np.abs(body(p) - .040) - .020, np.maximum(np.abs(slit(p) + .030) - .034, .41 - p[..., 1])), np.maximum(p[..., 1] - 1.07, -p[..., 2]), .008)
    def wave(p):                                   # overlapping waves along the hem
        u = np.arctan2(p[..., 0], p[..., 2]) * .62; y = p[..., 1] - .425; out = FAR(p)
        for row in range(2): c = ((u / .130 + .5 * row) % 1 - .5) * .130; r = np.hypot(c, y - .050 * row); out = np.minimum(out, np.maximum(np.minimum(np.abs(r - .058) - .0075, np.abs(r - .033) - .0070), .050 * row - y))
        return np.maximum(np.maximum(np.abs(coat(p)) - .006, out), .40 - p[..., 1])
    # beads made of glass fishing floats
    BD = []
    for a in np.linspace(-np.pi, np.pi, 17)[:-1]:
        c = V(np.sin(a), 0, np.cos(a)); y = 1.045 - .155 * (.5 + .5 * np.cos(a)); r = next(r for r in np.linspace(.9, .1, 300) if body((c * r + V(0, y, 0))[None])[0] < .062); BD.append((tuple(c * r + V(0, y, 0)), .098 if abs(a) < .1 else .068))
    beads = dots(BD); net = lambda p: np.maximum(np.abs(beads(p)) - .008, np.minimum.reduce([np.minimum(np.minimum(np.abs((p - V(*c))[..., 1]), np.abs((p - V(*c)) @ unit(c[2], 0, -c[0]))) - .0055 + 9 * (L(p - V(*c)) > r + .02), FAR(p)) for c, r in BD]))
    # the towel folded on its head
    towel = lambda p: (lambda q: np.minimum.reduce([block(q, (0, .022, 0), (.215, .026, .140), .022), block(q, (.006, .070, .004), (.205, .024, .132), .022), block(q, (-.004, .114, 0), (.198, .022, .126), .020)]) - .004 * np.sin(q[..., 0] * 23) * np.sin(q[..., 2] * 19))(tilt(p, (.02, 1.655, .03), .06, -.10))
    towel_b = lambda p: np.maximum(np.abs(towel(p)) - .005, (lambda q: np.minimum(np.abs(np.abs(q[..., 0]) - .135) - .016, np.abs(np.abs(q[..., 0]) - .092) - .007))(tilt(p, (.02, 1.655, .03), .06, -.10)))
    # the curtain with the sign for hot water
    front = lambda p: body(p) - .058
    curt = lambda p: smax(np.abs(front(p) - .012 * np.sin(p[..., 0] * 34)) - .011, np.maximum.reduce([np.abs(p[..., 0]) - .250, p[..., 1] - .775, .285 - p[..., 1], .1 - p[..., 2], np.where(p[..., 1] < .52, .007 - np.minimum(np.abs(p[..., 0] - .088), np.abs(p[..., 0] + .088)), -9.)]), .006)
    rod = lambda p: np.maximum(np.abs(front(p)) - .024, np.maximum(np.abs(p[..., 1] - .780) - .022, np.maximum(np.abs(p[..., 0]) - .285, -p[..., 2])))
    im = Image.new("L", (240, 240)); d_ = ImageDraw.Draw(im); T_ = lambda q: [(120 + a * 100, 120 - b * 100) for a, b in q]
    for q, w in (([(-.62, .62), (-.70, .10), (-.62, -.42), (-.50, -.10), (-.22, .30), (.18, .46), (.54, .32), (.66, -.02), (.50, -.34), (.18, -.44), (-.08, -.30)], 26), ([(.10, .92), (.16, .30), (.12, -.40), (-.02, -.72), (-.26, -.94)], 26)):      # drawn by hand: the letter yu
        q = [(a, b) for a, b, _ in smooth([(a, b, 0.) for a, b in q], 8)]; d_.line(T_(q), fill=255, width=w, joint="curve")
        for a, b in T_(q): d_.ellipse([a - w / 2, b - w / 2, a + w / 2, b + w / 2], fill=255)
    G = np.asarray(im) > 128
    def sign(p):
        i = np.clip((120 + p[..., 0] / .165 * 100).astype(int), 0, 239); j = np.clip((120 - (p[..., 1] - .545) / .165 * 100).astype(int), 0, 239)
        return np.maximum(np.abs(front(p) - .012 * np.sin(p[..., 0] * 34)) - .017, np.where(G[j, i], -.006, .006)) + np.where((p[..., 2] < .1) | (np.abs(p[..., 1] - .545) > .18), 9., 0)
    # the ladle, and the stream that never ends
    LQ = V(-.560, 1.560, .640); ax = unit(.42, .86, .28); s_ = lambda p: (p - LQ) @ ax; rr = lambda p: L((p - LQ) - s_(p)[..., None] * ax)
    cup = lambda p: smax(np.maximum(rr(p) - .135, np.abs(s_(p)) - .100), -np.maximum(rr(p) - .108, -.075 - s_(p)), .008); hoop = lambda p: np.maximum(np.abs(rr(p) - .137) - .009, np.abs(np.abs(s_(p)) - .062) - .013)
    handle = lambda p: cap(p, tuple(LQ - ax * .02), (-.96, .98, .22), .026, .022)
    lip = LQ + ax * .09 + unit(.55, -.45, .30) * .085; ST = [tuple(LQ + ax * .03), tuple(lip), tuple(lip + V(.10, -.10, .08)), tuple(lip + V(.15, -.45, .13)), tuple(lip + V(.17, -.95, .15)), tuple(lip + V(.17, -1.45, .15))]
    stream = lambda p: rope(p, ST, [.085, .070, .055, .048, .052, .085], .02, 6) - .008 * np.sin(p[..., 1] * 31 + p[..., 0] * 40)
    gush = lambda p: np.maximum(np.abs(stream(p)) - .008, np.sin(np.arctan2(p[..., 0] - ST[3][0], p[..., 2] - ST[3][2]) * 3 + p[..., 1] * 5) * .02 + .010)
    end = V(*ST[-1]); SP = [(tuple(end + V(r * np.sin(a), h, r * np.cos(a))), s) for a, r, h, s in ((.2, .17, .10, .030), (1.4, .20, .16, .022), (2.7, .16, .08, .026), (3.9, .19, .19, .020), (5.1, .21, .10, .030), (.8, .27, .24, .015), (4.4, .28, .06, .018))]
    # the tub on its hip, with the ships it once sank as bath toys
    TC = V(.930, .600, .560); q_ = lambda p: tilt(p, TC, .08, -.06); tr = lambda q: np.hypot(q[..., 0], q[..., 2]); side = lambda q: .235 + .16 * q[..., 1]
    tub = lambda p: (lambda q: smax(smax(tr(q) - side(q) - .004 * (np.abs(((np.arctan2(q[..., 0], q[..., 2]) * 16 / (2 * np.pi)) % 1) - .5) < .43), np.abs(q[..., 1]) - .130, .008), -np.maximum(tr(q) - side(q) + .028, -.09 - q[..., 1]), .006))(q_(p))
    band = lambda p: (lambda q: np.maximum(np.abs(tr(q) - side(q) - .006) - .010, np.minimum(np.abs(q[..., 1] - .055) - .014, np.abs(q[..., 1] + .070) - .014)))(q_(p))
    bath = lambda p: (lambda q: np.maximum(tr(q) - side(q) + .026, np.abs(q[..., 1] - .070 - .006 * np.sin(q[..., 0] * 30)) - .012))(q_(p))
    foam = lambda p: (lambda q: np.minimum.reduce([L(q - V(r * np.sin(a), .095 + .02 * np.cos(a * 3), r * np.cos(a))) - s for a, r, s in ((.3, .19, .050), (.8, .20, .040), (1.3, .19, .055), (1.9, .20, .042), (2.6, .19, .048), (4.6, .19, .040), (5.4, .20, .052), (5.9, .20, .036))]))(q_(p))
    def ship(p, part):
        q = q_(p) - V(0, .125, 0); x, y, z = turn(q[..., 0], q[..., 2], .6)[0], q[..., 1], turn(q[..., 0], q[..., 2], .6)[1]
        if part == "hull": return smax(ell(np.stack([x, y - .035, z], -1), (0, 0, 0), (.140, .085, .062)), y - .035 - .9 * x * x, .005)
        if part == "mast": return np.minimum(np.maximum(np.hypot(x, z) - .008, np.abs(y - .15) - .14), np.maximum(np.abs(ell(np.stack([x, y - .035, z], -1), (0, 0, 0), (.144, .088, .066))) - .007, np.abs(y - .015 - .9 * x * x) - .009))
        return np.maximum(np.maximum(np.abs(x - .02 - 1.8 * (y - .165) * (.27 - y) * 0 - .035 * np.cos(np.clip(z / .085, -1.6, 1.6))) - .008, np.abs(z) - .082 + .10 * (y - .10)), np.abs(y - .175) - .080)
    # the sea it stands in
    ang = lambda p: np.arctan2(p[..., 0], p[..., 2]); edge = lambda p: np.hypot(p[..., 0], (p[..., 2] - .06) * 1.06) - 1.02 - .045 * np.sin(ang(p) * 5 + .6) - .022 * np.sin(ang(p) * 11)
    pool = lambda p: smax(edge(p), np.abs(p[..., 1] - .015) - .024 - .006 * np.sin(p[..., 0] * 14 + 3 * np.sin(p[..., 2] * 7)), .012)
    lace = lambda p: np.minimum(np.hypot(edge(p) * .8, p[..., 1] - .020) - .026 - .008 * np.sin(ang(p) * 23), np.maximum(np.abs(np.hypot(p[..., 0] * .88, p[..., 2]) - .755 - .02 * np.sin(ang(p) * 7)) - .012 - .008 * np.sin(ang(p) * 4), np.abs(p[..., 1] - .040) - .010))
    brow = lambda p: np.maximum(np.abs(body(p)) - .010, L((sx(p) - V(.150, 1.478, 0)) * V(.80, 1.35, 0)) - .026); smile = lambda p: np.maximum(np.abs(body(p)) - .009, np.maximum(np.abs(np.hypot(p[..., 0], p[..., 1] - 1.262) - .062) - .0085, p[..., 1] - 1.232) + np.where(p[..., 2] < 0, 9., 0))
    B = [("root", None, (0, 0, 0)), ("body", 0, (0, .20, 0)), ("head", 1, (0, 1.02, 0)), ("arm_a", 1, (-.42, .98, .02)), ("arm_b", 1, (.42, .96, .02)), ("ladle", 3, HR), ("tub", 4, tuple(map(float, TC))), ("ship", 6, tuple(map(float, TC + V(0, .1, 0)))), ("sea", 0, (0, 0, 0))]
    def flesh(v):
        a = ss(.44, .66, -v[:, 0]) * ss(.62, .76, v[:, 1]); b = ss(.46, .68, v[:, 0]) * ss(.36, .46, v[:, 1]); h = ss(.98, 1.18, v[:, 1]) * (1 - a) * (1 - b); s = (1 - ss(.05, .28, v[:, 1])); return {"arm_a": a, "arm_b": b * (1 - s), "head": h, "sea": s * (1 - a), "body": np.clip(1 - a - b * (1 - s) - h - s * (1 - a), 0, 1)}
    H = ((-1.0, .0, -.80), (1.08, 1.70, .80)); C = ((-1.0, .36, -.62), (1.02, 1.18, .66)); FR = ((-.32, .26, .2), (.32, .84, .68)); TB = (tuple(TC - V(.31, .20, .31)), tuple(TC + V(.31, .46, .31))); LD = ((-1.02, .92, .16), (-.36, 1.74, .86))
    P = {"hide": (hide, *H, .0165, flesh), "star": (stars, *H, .0085, flesh), "coat": (coat, *C, .0110, flesh), "wave": (wave, (-.75, .38, -.62), (.75, .56, .66), .0072, "body"), "lapel": (collar, (-.42, .38, .0), (.42, 1.12, .66), .0085, "body"), "bead": (beads, (-.66, .80, -.62), (.66, 1.14, .66), .0095, "body"), "net": (net, (-.66, .80, -.62), (.66, 1.14, .66), .0072, "body"),
         "towel": (towel, (-.26, 1.60, -.17), (.30, 1.84, .23), .0070, "head"), "towel_b": (towel_b, (-.26, 1.60, -.17), (.30, 1.84, .23), .0060, "head"), "curtain": (curt, *FR, .0070, "body"), "rod": (rod, *FR, .0070, "body"), "sign": (sign, *FR, .0056, "body"),
         "cup": (cup, *LD, .0085, "ladle"), "hoop": (hoop, *LD, .0070, "ladle"), "handle": (handle, *LD, .0085, "ladle"), "stream": (stream, (-.62, -.02, .58), (-.10, 1.70, 1.10), .0105, "ladle"), "gush": (gush, (-.62, .0, .58), (-.10, 1.70, 1.10), .0085, "ladle"), "drop": (dots(SP), tuple(end - V(.34, .0, .34)), tuple(end + V(.34, .30, .34)), .0065, "sea"),
         "tub": (tub, *TB, .0085, "tub"), "band": (band, *TB, .0070, "tub"), "bath": (bath, *TB, .0085, "tub"), "foam": (foam, *TB, .0085, "tub"), "hull": (lambda p: ship(p, "hull"), *TB, .0065, "ship"), "mast": (lambda p: ship(p, "mast"), *TB, .0055, "ship"), "sail": (lambda p: ship(p, "sail"), *TB, .0055, "ship"),
         "pool": (pool, (-1.15, -.04, -1.10), (1.15, .06, 1.20), .0120, "root"), "lace": (lace, (-1.15, -.02, -1.10), (1.15, .06, 1.20), .0085, "root"), "brow": (brow, (-.22, 1.42, .1), (.22, 1.54, .45), .0060, "head"), "smile": (smile, (-.10, 1.17, .1), (.10, 1.25, .48), .0050, "head")}
    look = dict(eye=(.152, 1.362, .070, .084), iris=((40, 150, 170), (190, 255, 226)), ink=(12, 14, 34), cheek=(.232, 1.268, (214, 96, 128)), mouth=(1., "none"), depth=(.10, .60))
    make("umisento", B, P, (body, (-.275, .275), (1.235, 1.455), look, "head", .006), .36)

# ---- Shenmira: the clam that breathes mirages, telling fortunes from its own shell ---
def shenmira():
    ang = lambda p: np.arctan2(p[..., 0], p[..., 2]); N = 18
    bowl_o = lambda p: ell(p, (0, .34, .0), (.70 + 0., .335, .60)) - .016 * np.cos(ang(p) * N); lip = lambda p: .345 + .030 * np.cos(ang(p) * N) + .05 * np.clip(p[..., 2], 0, 1)
    bowl = lambda p: smax(smax(bowl_o(p), -(bowl_o(p) + .040), .01), p[..., 1] - lip(p), .012)
    bowl = (lambda f: lambda p: smax(f(p), .012 - p[..., 1], .02))(bowl)
    bband = lambda p: np.maximum(np.maximum(np.abs(bowl_o(p)) - .007, np.minimum(np.abs(p[..., 1] - .255 - .02 * np.cos(ang(p) * N)) - .017, np.abs(p[..., 1] - .165 - .02 * np.cos(ang(p) * N)) - .012)), .03 - p[..., 1])
    # the raised half: a fan that leans over her like a canopy
    O = V(0, .30, -.44); R = 1.30
    def fan(p): q = p - O; r = np.hypot(q[..., 0], q[..., 1]); a = np.arctan2(q[..., 0], q[..., 1]); k = r / R; w = .030 * np.cos(a * 13) * np.clip(k * 1.4, 0, 1); z = -.16 * np.sin(np.pi * np.clip(k, 0, 1)) + .46 * np.clip(k - .35, 0, 1) ** 2 + .16 * np.abs(a) ** 2 * k - w * .8; return r, a, k, q[..., 2] - z
    rim_ = lambda p: (lambda r, a, k, z: np.maximum(r - R * (1 - .10 * np.abs(a) ** 1.6) - .035 * np.cos(a * 13), (np.abs(a) - 1.28) * np.maximum(r, .12)))(*fan(p))
    outer = lambda p: smax(np.abs(fan(p)[3] + .016) * .72 - .017, rim_(p) * .9, .012); inner = lambda p: smax(np.abs(fan(p)[3] - .018) * .72 - .012, rim_(p) * .9 + .040, .010)
    glow = lambda p: (lambda r, a, k, z: np.maximum(np.abs(z - .034) * .72 - .005, np.maximum(np.minimum(np.abs(k - .62 - .02 * np.cos(a * 13)) * R - .014, np.abs(k - .78 - .02 * np.cos(a * 13)) * R - .022), rim_(p) + .06)))(*fan(p)); arcs = lambda p: (lambda r, a, k, z: np.maximum(np.abs(z + .040) * .72 - .006, np.maximum(np.minimum(np.abs(k - .60 - .02 * np.cos(a * 13)) * R - .030, np.abs(k - .82 - .02 * np.cos(a * 13)) * R - .020), rim_(p) + .02)))(*fan(p))
    hinge = lambda p: smin(ell(p, (0, .30, -.47), (.260, .085, .090)), ell(sx(p), (.250, .33, -.47), (.090, .080, .050)), .05)
    # the soft mantle that fills the shell, with a scallop's row of blue eyes
    frill = lambda p: smax(np.abs(p[..., 1] - .345 - .030 * np.sin(ang(p) * 15) - .05 * np.clip(p[..., 2], 0, 1)) * .8 - .020, ell(p * V(1, 0, 1), (0, 0, 0), (.640, 1., .545)) - .012 * np.sin(ang(p) * 15 + 1), .018)
    EY = []
    for i in range(20):
        a = 2 * np.pi * (i + .5) / 20
        if abs(abs(a - np.pi)) < .75: continue
        s = 1 / np.sqrt((np.sin(a) / .640) ** 2 + (np.cos(a) / .545) ** 2) - .020; EY.append(((s * np.sin(a), .376 + .030 * np.sin(a * 15) + .05 * max(np.cos(a) * s, 0), s * np.cos(a)), .019))
    # herself: a robe that is one long mantle, a pearl face and hair rolled into two loops
    F_ = lambda p: 1 + .05 * np.sin(ang(p) * 9) * np.clip((.62 - p[..., 1]) / .3, 0, 1)
    robe = lambda p: smin(smax((np.hypot(p[..., 0], p[..., 2] * 1.12) / F_(p) - np.interp(p[..., 1], [.33, .40, .55, .68, .76, .86], [.330, .270, .190, .140, .135, .120]).astype(np.float32)) * .8, np.maximum(.33 - p[..., 1], p[..., 1] - .87), .03), ell(sx(p), (.105, .815, .0), (.075, .060, .070)), .05)
    sash = lambda p: smax(np.abs(robe(p) - .006) - .012, np.abs(p[..., 1] - .665) - .050, .006); knot = lambda p: smin(ell(tilt(sx(p), (.050, .670, .165), 0, .35), (0, 0, 0), (.062, .036, .024)), L(p - V(0, .668, .172)) - .028, .01)
    tails = lambda p: np.minimum(tape(p, [(.02, .66, .175), (.05, .55, .215), (.04, .46, .275)], [.012, .024, .036], (1, 0, 0)) - .006, tape(p, [(-.02, .66, .175), (-.06, .57, .210), (-.07, .49, .260)], [.012, .022, .032], (1, 0, 0)) - .006)
    lapel = lambda p: np.maximum(np.abs(robe(p) - .008) - .009, np.maximum(np.abs(np.abs(p[..., 0] + .012 - .0) - .62 * (p[..., 1] - .705)) - .020, np.maximum(.705 - p[..., 1], -p[..., 2])))
    neck = lambda p: cap(p, (0, .82, .0), (0, .94, .02), .058, .055); head = lambda p: smin(ell(p, (0, 1.045, .040), (.200, .185, .185)), ell(p, (0, .955, .085), (.095, .070, .090)), .06)
    hair = lambda p: smin(smax(ell(p, (0, 1.080, .010), (.222, .205, .205)), np.minimum(p[..., 2] - .075 - .35 * np.clip(p[..., 1] - 1.10, 0, 1) - .10 * np.clip(np.abs(p[..., 0]) - .10, 0, 1), 9.), .02), rope(p, [(0, 1.10, -.14), (.03, .90, -.23), (-.02, .68, -.27), (.05, .50, -.30), (.02, .40, -.24)], [.150, .115, .090, .065, .010], .03, 5), .04)
    fringe = lambda p: np.minimum.reduce([rope(sx(p), [(.005, 1.240, .110), (.085, 1.215, .185), (.160, 1.130, .165), (.200, 1.010, .100)], [.030, .038, .034, .012], .01, 5), rope(sx(p), [(.170, 1.12, .110), (.215, 1.00, .110), (.205, .87, .130), (.230, .78, .150)], [.030, .028, .020, .003], .01, 5)])
    def loops(p): q = tilt(sx(p), (.150, 1.330, -.030), .0, -.42); return np.hypot(np.hypot(q[..., 0] / .80, q[..., 1] / 1.25) * 1. - .108, q[..., 2] * .95) - .036 - .003 * np.sin(np.arctan2(q[..., 0], q[..., 1]) * 6)
    ties = lambda p: np.maximum(L((sx(p) - V(.115, 1.232, -.02))) - .050, 0 * p[..., 0] - 9.)
    horn = lambda p: np.minimum(rope(sx(p), [(.070, 1.225, .120), (.090, 1.310, .150), (.080, 1.385, .150)], [.024, .018, .008], .01, 4), cap(sx(p), (.088, 1.300, .148), (.135, 1.345, .165), .014, .007))
    mark = lambda p: np.maximum(np.abs(head(p)) - .008, np.minimum.reduce([L((p - V(.020 * np.sin(a), 1.158 + .020 * np.cos(a), 0)) * V(1, 1, 0)) - .012 for a in np.arange(5) * 2 * np.pi / 5]) + np.where(p[..., 2] < 0, 9., 0))
    finear = lambda p: (lambda q: smax(np.maximum(np.abs(q[..., 2] + .10 * q[..., 0]) - .008 - .004 * np.cos(np.arctan2(q[..., 1], q[..., 0]) * 16), np.hypot(q[..., 0], q[..., 1]) - .150 - .022 * np.cos(np.arctan2(q[..., 1], q[..., 0]) * 8)), np.abs(np.arctan2(q[..., 1], np.maximum(q[..., 0], 1e-4)) - .15) * .12 - .085, .006))(sx(p) - V(.165, 1.020, .055))
    TP = [(.10, .42, -.12), (.42, .46, -.16), (.66, .55, .06), (.76, .44, .30), (.80, .22, .44), (.72, .10, .62), (.52, .14, .74), (.38, .27, .74)]; TR = [.10, .100, .092, .080, .066, .052, .038, .022]
    tail = lambda p: rope(p, TP, TR, .02, 6); TQ = smooth(TP, 6)
    tring = lambda p: np.maximum(np.abs(tail(p)) - .007, np.minimum.reduce([np.abs((p - V(*TQ[i])) @ unit(*(V(*TQ[i + 1]) - V(*TQ[i - 1])))) - .011 + 9 * (L(p - V(*TQ[i])) > .125) for i in range(9, 40, 3)]))
    ridge = locks([(TQ[i], tuple(V(*TQ[i]) + V(0, .10, 0) + .035 * unit(TQ[i][0], 0, TQ[i][2] - .1)), tuple(V(*TQ[i]) + V(0, .150, 0) + .10 * unit(TQ[i][0], 0, TQ[i][2] - .1)), .030) for i in range(8, 32, 4)], .004)
    e = V(*TP[-1]); plume = locks([(tuple(e), tuple(e + V(-.06 + .05 * k, .10, .02 * k)), tuple(e + V(-.05 + .11 * k, .24 - .05 * abs(k), .03 * k)), .040) for k in (-1, 0, 1)], .01)
    ear = lambda p: np.minimum(L(sx(p) - V(.232, .915, .055)) - .022, cap(sx(p), (.222, .99, .05), (.232, .93, .055), .004, .004))
    # sleeves: one hand over the pearl, the other with a long pipe
    SL = lambda p: smin(cap(p, (.12, .81, .0), (.285, .640, .130), .058, .075), cap(p, (.285, .640, .130), (.215, .615, .330), .078, .120), .03); SR = lambda p: smin(cap(p, (-.12, .81, .0), (-.320, .690, .080), .058, .075), cap(p, (-.320, .690, .080), (-.400, .790, .245), .078, .118), .03)
    open_l = lambda p: np.maximum(cap(p, (.250, .625, .230), (.200, .612, .400), .062, .108), 0 * p[..., 0] - 9.); open_r = lambda p: cap(p, (-.360, .740, .165), (-.420, .815, .310), .060, .106)
    drape = lambda p: np.minimum(tape(p, [(.250, .60, .28), (.285, .49, .30), (.300, .39, .33)], [.110, .100, .045], (.45, 0, -1)) - .010, tape(p, [(-.375, .74, .20), (-.410, .58, .20), (-.420, .44, .23)], [.110, .100, .040], (.6, 0, .8)) - .010)
    sleeve = lambda p: smin(np.minimum(smax(smax(SL(p), (p - V(.215, .615, .345)) @ unit(-.33, -.10, .94), .012), -open_l(p), .006), smax(smax(SR(p), (p - V(-.405, .795, .262)) @ unit(-.42, .50, .76), .012), -open_r(p), .006)), drape(p), .025)
    hem = lambda p: np.minimum(np.maximum(np.abs(SL(p)) - .012, np.abs((p - V(.215, .615, .345)) @ unit(-.33, -.10, .94) + .014) - .016), np.maximum(np.abs(SR(p)) - .012, np.abs((p - V(-.405, .795, .262)) @ unit(-.42, .50, .76) + .014) - .016))
    def hand(p, w, t, side, fan_):
        d = cap(p, w, t, .030, .036); f = unit(*(V(*t) - V(*w))); s = V(*side)
        for k in (-1.2, -.4, .4, 1.2): a = V(*t) + s * k * .020; d = smin(d, chain(p, [tuple(a), tuple(a + f * .045 + s * k * .010 * fan_ + V(0, .010, 0)), tuple(a + f * .085 + s * k * .020 * fan_ - V(0, .012 * (1 + fan_), 0))], [.015, .013, .008], .004), .010)
        return d
    hands = lambda p: np.minimum(hand(p, (.235, .620, .28), (.150, .648, .425), (.9, .1, .4), 1.), hand(p, (-.385, .770, .22), (-.430, .850, .345), (.5, .6, -.2), -.6))
    PC = V(.030, .520, .455); pearl = lambda p: L(p - PC) - .110; stand = lambda p: np.minimum(np.hypot(np.hypot(p[..., 0] - PC[0], p[..., 2] - PC[2]) - .062, p[..., 1] - .428) - .018, np.maximum(np.hypot(p[..., 0] - PC[0], p[..., 2] - PC[2]) - .050 - .5 * np.abs(p[..., 1] - .395), np.abs(p[..., 1] - .395) - .035))
    pipe = lambda p: rope(p, [(-.200, .955, .275), (-.340, .895, .335), (-.470, .860, .400), (-.620, .845, .470)], [.010, .011, .012, .013], .004, 5); metal = lambda p: np.minimum.reduce([rope(p, [(-.200, .955, .275), (-.262, .926, .303)], [.011, .015], .004, 3), rope(p, [(-.590, .846, .456), (-.660, .845, .490), (-.695, .880, .505)], [.016, .017, .022], .006, 5), smax(np.maximum(np.hypot(p[..., 0] + .698, p[..., 2] - .506) - .040 - .15 * (p[..., 1] - .90), np.abs(p[..., 1] - .915) - .030), -np.maximum(np.hypot(p[..., 0] + .698, p[..., 2] - .506) - .027, .905 - p[..., 1]), .005)])
    # the mist from the pipe, and the town as it was before the water came
    M = V(-.70, 1.52, .40); swirl = lambda p: rope(p, [(-.698, .93, .506), (-.740, 1.03, .515), (-.655, 1.13, .490), (-.745, 1.24, .455), (-.68, 1.36, .43), tuple(M - V(0, .06, 0))], [.012, .034, .044, .058, .080, .120], .02, 7)
    PF = [((-.24, .0, .02), .105), ((-.12, -.03, .08), .130), ((.04, -.04, .06), .145), ((.18, -.01, .02), .115), ((.29, .02, -.02), .070), ((-.34, .02, .0), .060), ((-.10, .0, -.11), .120), ((.09, .0, -.11), .120)]
    def cloud(p):
        d = FAR(p)
        for c, r in PF: d = smin(d, ell(p, tuple(M + V(*c)), (r, r * .78, r)), .03)
        return d
    mist = lambda p: smin(swirl(p), cloud(p), .04); curl = lambda p: np.minimum(rope(p, [tuple(M + V(*c)) for c in ((.28, .0, .02), (.38, .04, .03), (.42, .11, .03), (.37, .15, .03), (.335, .115, .03))], [.055, .042, .032, .022, .008], .01, 5), rope(p, [tuple(M + V(*c)) for c in ((-.33, .0, .02), (-.43, .01, .03), (-.48, .07, .03), (-.44, .115, .03), (-.405, .085, .03))], [.050, .038, .030, .020, .008], .01, 5))
    HS = [(-.215, .04, .055, .085, 0), (-.085, .075, .060, .125, 1), (.165, .05, .058, .095, 0), (.055, .10, .045, .090, 1), (-.150, -.075, .050, .150, 0), (.115, -.080, .055, .150, 1)]; TW = (.020, -.02, .042, .300)
    def town(p, part, hue=0):
        q = p - M - V(0, .06, 0); d = FAR(p)
        for x, z, w, h, k in HS + [(*TW, 2)]:
            u, v, s = np.abs(q[..., 0] - x), q[..., 1], np.abs(q[..., 2] - z); H_ = .075 if k < 2 else .110
            if part == "wall":
                if k == hue: d = np.minimum(d, np.maximum(np.maximum(u - w, s - w * .8), np.maximum(-v - .03, v - h - np.where(k < 2, np.clip(w - u, 0, 1) * 1.1, 0))))
            elif part == "roof": d = np.minimum(d, np.maximum(np.maximum(u - w - .014, s - w * .8 - .014), np.abs(v - h - .010 - (w - u) * 1.15) * .66 - .010) if k < 2 else smax(np.maximum(u, s) - (w + .014) * np.clip(1 - (v - h) / H_, 0, 1), h - v, .003) * .8)
            elif k < 2: d = np.minimum(d, np.maximum(np.abs(s - w * .8) - .004, np.maximum(np.abs(u - w * .48) - w * .17, np.abs(((v - .015) / .062) % 1 - .45) * .062 - .017) + 9 * ((v > h) | (v < .015))))
            else: d = np.minimum(d, np.maximum(np.abs(s - w * .8) - .005, np.hypot(u, v - h + .050) - .026)); d = np.minimum(d, np.maximum(np.abs(u - w) - .005, np.hypot(q[..., 2] - z, v - h + .050) - .024))
        return d
    # strings of pearls that hang from the canopy
    ST = [];
    for m in (-1, 1):
        for i, (a, n) in enumerate(((.92, 6), (.72, 8), (.52, 6))):
            r = R * (1 - .10 * a ** 1.6) - .05; x, y = r * np.sin(a), r * np.cos(a)
            for j in range(n): c = V(m * x, O[1] + y - .02 - j * .062, O[2]); z = -float(fan(c[None])[3][0]); ST.append(((c[0], c[1], O[2] + z + .050), .038 if j == n - 1 else .023))
    drops = [s for s in ST if s[1] > .02]; pearls = [s for s in ST if s[1] < .02]
    B = [("root", None, (0, 0, 0)), ("body", 0, (0, .36, 0)), ("head", 1, (0, .93, .02)), ("canopy", 0, tuple(map(float, O))), ("arm_p", 1, (-.12, .81, 0)), ("arm_o", 1, (.12, .81, 0)), ("mist", 0, (-.698, .93, .506)), ("mirage", 6, tuple(map(float, M))), ("loop_l", 2, (.12, 1.24, -.02)), ("loop_r", 2, (-.12, 1.24, -.02)), ("tress", 2, (0, 1.0, -.18)), ("pearl", 1, tuple(map(float, PC)))]
    F = ((-1.36, .20, -.75), (1.36, 1.72, .26)); arm = lambda v: {"arm_o": (v[:, 0] > 0) * 1., "arm_p": (v[:, 0] <= 0) * 1.}; HD = ((-.30, .80, -.32), (.30, 1.52, .28)); MI = (tuple(M - V(.52, .20, .27)), tuple(M + V(.48, .52, .26)))
    P = {"shell": (bowl, (-.76, .0, -.66), (.76, .44, .66), .0110, "root"), "stripe": (bband, (-.76, .0, -.66), (.76, .34, .66), .0085, "root"), "fan": (outer, *F, .0135, "canopy"), "nacre": (inner, *F, .0135, "canopy"), "sheen": (glow, *F, .0100, "canopy"), "arc": (arcs, *F, .0110, "canopy"), "hinge": (hinge, (-.38, .20, -.60), (.38, .43, -.36), .0100, "root"),
         "frill": (frill, (-.68, .26, -.60), (.68, .44, .60), .0095, "root"), "peep": (dots(EY), (-.68, .32, -.60), (.68, .47, .60), .0068, "root"), "robe": (robe, (-.37, .30, -.34), (.37, .90, .34), .0085, "body"), "sash": (sash, (-.22, .58, -.20), (.22, .74, .20), .0065, "body"), "knot": (lambda p: np.minimum(knot(p), tails(p)), (-.14, .42, .10), (.14, .73, .32), .0058, "body"), "lapel": (lapel, (-.17, .68, .0), (.17, .90, .20), .0055, "body"),
         "skin": (lambda p: smin(head(p), neck(p), .02), (-.22, .80, -.16), (.22, 1.25, .25), .0075, rise(.88, .97)), "hand": (hands, (-.56, .58, .18), (.32, .96, .56), .0058, arm), "hair": (hair, (-.24, .36, -.42), (.24, 1.32, .25), .0085, lambda v: (lambda t: {"tress": t, "head": 1 - t})(ss(-.10, -.20, v[:, 2]) * ss(1.05, .85, v[:, 1]) if False else (1 - ss(.82, 1.02, v[:, 1])))), "fringe": (fringe, (-.26, .76, .05), (.26, 1.29, .25), .0060, "head"), "loop": (loops, (-.34, 1.16, -.09), (.34, 1.54, .04), .0070, "loop_"),
         "tie": (ties, (-.18, 1.17, -.08), (.18, 1.30, .04), .0060, "head"), "horn": (horn, (-.16, 1.19, .08), (.16, 1.41, .19), .0050, "head"), "mark": (mark, (-.05, 1.11, .1), (.05, 1.21, .25), .0040, "head"), "earring": (ear, (-.27, .88, .02), (.27, 1.0, .09), .0045, "head"),
         "finear": (finear, (-.36, .86, -.02), (.36, 1.20, .12), .0060, "head"), "tail": (tail, (-.05, .02, -.30), (.92, .68, .82), .0090, "root"), "ring": (tring, (.2, .02, -.30), (.92, .68, .82), .0072, "root"), "ridge": (ridge, (.2, .08, -.30), (1.02, .78, .90), .0068, "root"), "plume": (plume, (.12, .2, .62), (.60, .58, .86), .0068, "root"),
         "sleeve": (sleeve, (-.56, .36, -.08), (.42, .96, .46), .0085, arm), "hem": (hem, (-.56, .46, .10), (.36, .96, .46), .0065, arm), "pearl": (pearl, tuple(PC - .13), tuple(PC + .13), .0085, "pearl"), "stand": (stand, (-.10, .35, .33), (.16, .46, .58), .0060, "body"), "pipe": (pipe, (-.66, .81, .24), (-.17, .99, .52), .0050, "arm_p"), "metal": (metal, (-.77, .81, .24), (-.17, .99, .58), .0052, "arm_p"),
         "mist": (lambda p: np.minimum(mist(p), curl(p)), (-1.24, .90, .12), (-.22, 1.72, .68), .0115, lambda v: (lambda h: {"mirage": h, "mist": 1 - h})(ss(1.10, 1.45, v[:, 1]))), "house_a": (lambda p: town(p, "wall", 0), *MI, .0060, "mirage"), "house_b": (lambda p: town(p, "wall", 1), *MI, .0060, "mirage"), "house_c": (lambda p: town(p, "wall", 2), *MI, .0060, "mirage"), "roof": (lambda p: town(p, "roof"), *MI, .0060, "mirage"), "window": (lambda p: town(p, "window"), *MI, .0055, "mirage"),
         "bead": (dots(drops), (-1.25, .30, -.60), (1.25, 1.50, .30), .0080, "canopy")}
    look = dict(eye=(.088, 1.052, .044, .052), iris=((96, 50, 170), (255, 170, 214)), pupil="slit", ink=(56, 30, 66), lid=((214, 236, 242, 255), .34), tilt=-.010, lash=3, cheek=(.128, .985, (255, 168, 178)), brow=((120, 84, 150), 1.128, -.006, .008), mouth=(.952, "small"), depth=(.04, .40))
    make("shenmira", B, P, (head, (-.165, .165), (.930, 1.150), look, "head", .004), .38)

ALL_ = dict(boitawake=boitawake, umisento=umisento, shenmira=shenmira)
if __name__ == "__main__":
    for n in sys.argv[1:] or ALL_: ALL_[n]()

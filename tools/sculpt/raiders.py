"""Dresses the masked raiders of the wild. They have a face, hair and an outfit like the hero and Rook, and carry the mask of the monster they love.

stag    Candelhart:  a tall fighter in a wine-red cape with a fur collar, the stag mask on the side of his head; swings the cog maul.
peacock Lamperon:    a long-haired swordsman whose coat falls in feathers, a dark cloth mask over nose and mouth; fights with a feather sabre.
moth    Filamoth:    a girl in a cape of folded moth wings, her mask pushed up on her forehead; fights with a wing glaive.
The bodies, faces and hair are CC0 VRoid samples; the stag and the peacock wear the hair of another sample.
Usage: python tools/sculpt/raiders.py <folder with the .vrm samples> [stag] [peacock] [moth] [tools]
"""
import sys, hero
import people, sculpt, soldiers
from people import *
from fitted import Body, four
from villagers import skeleton
from wardrobe import WEAR, wear
from soldiers import note, run, JOBS, mesh, split, X, Y, Z, far
least = lambda *a: np.minimum.reduce(a); unit = lambda v: V(*v) / L(V(*v))
rot = lambda u, v, a: (u * np.cos(a) + v * np.sin(a), v * np.cos(a) - u * np.sin(a))
def hang(i, top): return note(lambda: (lambda m: m[:3] + (np.column_stack([m[0][:, 0], np.maximum(top - m[0][:, 1], 0)]).astype(np.float32),))(JOBS[i]()))   # how far each point hangs, for the wind
def pair(name, f, lo, hi, h):
    i = mesh(f, lo, hi, h); return {f"{name}_r": i, f"{name}_l": note(lambda: mirror(JOBS[i]()))}
# ---- masks: sculpted flat in front of the origin (u to the side, v up, w outwards), then set on the head -------------
def on(f, at, out, up, s=1.):
    w = unit(out); u = unit(np.cross(V(*up), w)); v = np.cross(w, u); at = V(*at); return lambda p: f(np.stack([(p - at) @ u, (p - at) @ v, (p - at) @ w], -1).astype(np.float32) / s) * s
def face_(p):                                         # a long stag's face, thin at the back
    x, y, z = np.abs(X(p)), Y(p), Z(p); wide = np.interp(y, [-.118, -.110, -.092, -.045, .02, .055, .080], [.001, .014, .023, .028, .056, .052, .020]).astype(np.float32)
    front = .040 - 6 * x ** 2 + .022 * np.clip(-y / .09, 0, 1) - .25 * np.clip(y - .03, 0, 1); return smax(smax((x - wide) * .8, np.maximum(-.117 - y, y - .078), .008), np.abs(z - front) - .0075, .006)
stag_mask = lambda p: np.maximum(face_(p), -(np.hypot((np.abs(X(p)) - .031) * 1.0 + (Y(p) - .018) * .4, (Y(p) - .018) * 2.1) - .017))
def stag_paint(p): x, y = np.abs(X(p)), Y(p); return np.maximum(face_(p) - .0022, least(np.maximum(np.maximum(np.abs(x - .30 * (y + .09)) - .0045, y - .062), .0 - y), np.maximum(np.abs(np.hypot(x - .031, (y - .018) * 1.4) - .027) - .0032, y - .018), np.maximum(x - .02, y + .088)))
def stag_ear(p): u, v = rot(np.abs(X(p)) - .082, Y(p) - .050, .45); return np.maximum(np.hypot(u, v * (2.2 + 9 * u)) - .036, np.abs(Z(p) - .012) - .007)
TINES = [[(.028, .070, .02), (.052, .115, .012), (.090, .150, .0), (.100, .205, -.012)], [(.052, .115, .012), (.040, .165, .022)], [(.090, .150, 0), (.135, .168, .0)]]
def antlers(p): q = sx(p); return least(*[cap(q, a, b, .0115 - .0022 * i, .0095 - .0024 * i) for l in TINES for i, (a, b) in enumerate(zip(l, l[1:]))]) - .001 * np.sin(Y(p) * 160)
antler_rings = lambda p: (lambda q: least(cap(q, (.031, .078, .019), (.035, .086, .018), .0155, .0155), cap(q, (.056, .119, .011), (.062, .124, .009), .0140, .0140)))(sx(p))
def moth_mask(p): x, y, z = np.abs(X(p)), Y(p), Z(p); f = smin(np.hypot(x - .036, y * 1.05 - .15 * x) - .036, np.hypot(x * 1.2, y + .022) - .024, .012); return smax(f, np.abs(z + 5.0 * x ** 2 - .010) - .008, .005)
moth_eye = lambda p: (lambda x, y, z: smax(np.hypot(x - .036, y * 1.05 - .15 * x) - .025, np.abs(z + 5.0 * x ** 2 - .016 - .010 * np.clip(1 - (np.hypot(x - .036, y) / .025) ** 2, 0, 1)) - .008, .004))(np.abs(X(p)), Y(p), Z(p))
def feelers(p):                                       # feathered antennae that sweep back
    q = sx(p); d = far(p); pts = [(.018, .035, .012), (.040, .075, .020), (.078, .110, .014), (.120, .125, -.010)]
    for a, b in zip(pts, pts[1:]):
        a, b = V(*a), V(*b); t = np.clip(((q - a) @ (b - a)) / ((b - a) @ (b - a)), 0, 1); r = q - a - t[..., None] * (b - a); d = np.minimum(d, L(r) - .0040); along = (q - a) @ unit(b - a); comb = np.abs((along / .0105) % 1 - .5) * .0105 - .0026
        d = np.minimum(d, np.maximum(np.maximum(np.hypot(X(r), Y(r)) - .020 * np.clip(1.2 - np.abs(X(q) - .065) * 9, .3, 1), np.abs(Z(r)) - .0028), np.maximum(comb, np.maximum(-along, along - L(b - a)))))
    return d
def cloth_(p, face, head, far_from):                            # a folded cloth over nose and mouth that hugs the face and ties at the ears
    q = p - head; x, y, z = np.abs(X(q)), Y(q), Z(q); top = .036 - .10 * x - 1.2 * np.clip(x - .055, 0, 1) ** 1.2 * .4; low = -.066 + .62 * np.clip(x - .020, 0, 1); return face(p), np.maximum(np.maximum(y - top, low - y), np.maximum(np.maximum(z + .010, x - .094), far_from(p) - .0115)), y - top
def cloth_mask(p, face, head, far_from): f, edge, _ = cloth_(p, face, head, far_from); y = Y(p) - head[1]; return smax(np.abs(f - .0055 - .0012 * np.sin((y + .25 * np.abs(X(p))) * 260) * (y < .012)) - .0030, edge, .003)
def cloth_hem(p, face, head, far_from): f, edge, top = cloth_(p, face, head, far_from); return np.maximum(np.maximum(np.abs(f - .0060) - .0042, edge), -top - .0050)
# ---- the stag, in Rook's measures ------------------------------------------------------------------------
def fur(p):                                           # a collar of fur over both shoulders
    th = np.arctan2(X(p), -(Z(p) + .005)); y = 1.575 + .012 * np.cos(th * 2) - .030 * np.clip(np.cos(th), 0, 1); r = np.hypot(np.hypot(X(p) / .145, (Z(p) + .002) / .115) - 1, 0) * .122 * np.sign(np.hypot(X(p) / .145, (Z(p) + .002) / .115) - 1); drop = y - Y(p)
    tuft = lambda n, s: np.abs(((th * n / 6.2832 + .22 * np.sin(drop * 40 + s)) % 1) - .5) * 2; k = .55 * tuft(17, 0) + .30 * tuft(29, 2) + .15 * tuft(47, 4)
    return (np.hypot(r, drop * .82) - .050 - .017 * k * np.clip(.6 + drop * 10, .2, 1.3)) * .62
def torn(x): k = np.abs(((x + .36) / .155) % 1 - .5) * 2; return .50 + .13 * (1 - k) + .16 * np.abs(x) + .05 * np.sin(x * 9 + 1) + .022 * np.abs(((x / .037) % 1) - .5)
def cape(p): x, y = X(p), Y(p); t = np.clip(1.50 - y, 0, 1.2); return smax(smax(smax(hero.sheet(p) - .0080, np.abs(x) - .175 - t * .21, .008), y - 1.56 + .25 * np.abs(x), .008), torn(x) - y, .004)
def cape_band(p): x, y = X(p), Y(p); t = np.clip(1.50 - y, 0, 1.2); return np.maximum(np.maximum(hero.sheet(p) - .0125, np.maximum(np.abs(x) - .178 - t * .21, torn(x) + .004 - y)), least(np.abs(y - .80 - .30 * np.abs(x)) - .011, np.abs(y - .765 - .30 * np.abs(x)) - .004, np.maximum(np.abs(np.abs(((x + .02) / .13) % 1 - .5) * .13 + (y - .845 - .30 * np.abs(x)) * .8 - .02) - .004, np.abs(y - .845 - .30 * np.abs(x)) - .024)))
def sashes(p):                                        # a sash that hangs at the left hip
    e, th = ering(p, 0, .172, .146); y = 1.150 + .030 * np.sin(th + .5); d = smax(np.abs(e) - .0085, np.abs(Y(p) - y) - .034 + .004 * np.sin(Y(p) * 200), .005); q = p - V(-.165, 1.13, -.075)
    for a, l, z in ((.22, .40, 0.), (-.06, .31, .035)): u, v = rot(Z(q) - z, Y(q), a); d = np.minimum(d, smax(np.maximum(np.abs(u) - .030 - .05 * np.clip(-v, 0, 1), np.abs(X(q) + .05 * v * -1 + .010 * np.sin(u * 90)) - .0055), np.maximum(v, -l + .10 * np.abs(u) * 6 - v) * .7, .004))
    return smin(d, ell(q, (-.004, .01, .01), (.026, .036, .040)), .01)
def bracer(p, y=1.534, z=.012, r=.0465, x0=.500, half=.085): s = sx(p); a = np.hypot(Y(s) - y, Z(s) + z); x = X(s); return smax(np.abs(a - r + (x - .42) * .05 - .004 * np.abs(np.sin(x * 62))) - .0060, np.abs(x - x0) - half + .10 * np.clip(Z(s) + z, 0, 1), .005)
bracer_rim = lambda p, y=1.534, z=.012, r=.0465, xs=(.420, .582): (lambda s: least(*[np.hypot(np.hypot(Y(s) - y, Z(s) + z) - r - .004 + (x - .42) * .05, X(s) - x) - .0065 for x in xs]))(sx(p))
buckle = lambda p: np.maximum(np.abs(np.maximum(np.abs(X(p)), np.abs(Y(p) - 1.172)) - .024) - .006, np.abs(Z(p) + .160) - .010)
def cross(p): e, _ = ering(p, 0, .168, .136); n = V(.776, -.630, 0); return smax(smax(np.abs(e) - .0065, np.abs((p - V(.130, 1.560, 0)) @ n) - .018, .004), np.abs(Y(p) - 1.365) - .20, .006)
def studs(p): n = V(.776, -.630, 0); a = V(.130, 1.560, 0); t = unit((-.630, -.776, 0)); e, _ = ering(p, 0, .168, .136); q = (p - a) @ t; return smax(np.hypot((p - a) @ n, (np.abs((q / .046) % 1 - .5)) * .046) - .0085, np.maximum(np.abs(e - .008) - .006, np.maximum(np.abs(Y(p) - 1.365) - .17, Z(p))), .003)
shin = lambda p: smax(smax(np.abs(shaft(p) - calf(Y(p)) - .014 - .05 * np.clip(Y(p) - .36, 0, 1)) - .0060, np.maximum(.15 - Y(p), Y(p) - .500 + .9 * np.abs(X(p) - .052)), .006), Z(p) - .012, .006); shin_rim = lambda p: np.maximum(np.maximum(np.abs(shaft(p) - calf(Y(p)) - .015 - .05 * np.clip(Y(p) - .36, 0, 1)) - .0095, np.abs(Y(p) - .485 + .9 * np.abs(X(p) - .052)) - .009), Z(p) - .010)
# ---- the peacock, in the hero's measures ----------------------------------------------------------------
PLUMES = [(-.150, .52, 0.), (.150, .52, 0.), (-.085, .64, .010), (.085, .64, .010), (0., .76, .020)]
def plume(p, i, grow=0., thick=.0060):                # one long feather of cloth, hanging from the belt
    x0, l, z0 = PLUMES[i]; t = np.clip(1.030 - Y(p), 0, 1); s = np.clip(t / l, 0, 1.2); u = X(p) - x0 * (1 + 1.25 * t); half = .050 + .055 * np.sin(np.pi * np.clip(s, 0, 1) ** 1.6 * .93) * (1 - .35 * np.clip(s - .8, 0, 1) * 5)
    back = .150 + z0 + .20 * t + .06 * t * t - 1.4 * X(p) ** 2 * np.clip(1 - t, .3, 1) + .25 * u ** 2 * 4; f = np.maximum((np.abs(u) - half * np.sqrt(np.clip((1.02 - s) * 6, 0, 1))) * .8, np.maximum(t - l, Y(p) - 1.03) * .8); return smax(f - grow, np.abs(Z(p) - back) - thick, .003), u, s, l
plumes = lambda k: lambda p: least(*[plume(p, i)[0] for i in k])
plume_rim = lambda p: least(*[np.maximum(plume(p, i, .002, .0095)[0], -plume(p, i, -.0085, .03)[0]) for i in range(5)])
def plume_eye(p, a, b, thick):
    d = far(p)
    for i in range(5): f, u, s, l = plume(p, i, 0, thick); r = np.hypot(u, (s - .82) * l * .72); d = np.minimum(d, np.maximum(f, np.maximum(r - b, a - r)))
    return d
quill = lambda p: least(*[(lambda r: np.maximum(r[0], np.maximum(np.abs(r[1]) - .0040, r[2] - .72)))(plume(p, i, 0, .0100)) for i in range(5)])
def tassets(p):                                       # two short feathers over each hip
    d = far(p); q = sx(p)
    for a, l in ((.95, .25), (1.55, .30)): t = np.clip(1.035 - Y(q), 0, 1); e, th = ering(q, 0, .196 + t * .22, .176 + t * .20); s = np.clip(t / l, 0, 1); d = np.minimum(d, smax(np.abs(e) - .0065 - .010 * (a > 1), np.maximum(np.abs(th - a) * .2 - (.030 + .040 * np.sin(np.pi * s ** 1.4 * .95)), np.maximum(t - l, Y(q) - 1.035)) * .8, .004))
    return d
# ---- the moth, sculpted in Rook's measures and made smaller for her ------------------------------------------
def wing_(p): x, y = np.abs(X(p)), Y(p); t = np.clip(1.50 - y, 0, 1.4); outer = .165 + .34 * np.clip(t, 0, .62) ** 1.1 - .55 * np.clip(t - .62, 0, 1) ** 1.35; low = 1.50 - 1.06 + 1.30 * np.clip(.17 - x, 0, 1) + .55 * np.clip(x - .20, 0, 1) + .012 * np.cos(x * 75); return np.maximum((x - outer) * .8, np.maximum((low - y) * .62, y - 1.545 + .25 * x)), x, t
def wing(p): return smax(hero.sheet(p) - .0080, wing_(p)[0], .005)
wing_rim = lambda p: np.maximum(hero.sheet(p) - .0125, np.maximum(wing_(p)[0] - .003, np.minimum(-wing_(p)[0] - .020, np.abs(wing_(p)[0] + .050) - .0055)) + 9 * (Y(p) > 1.43))
def spot(a, b, t): return lambda p: (lambda r: np.maximum(np.maximum(hero.sheet(p) - t, r - b), a - r))(np.hypot(np.abs(X(p)) - .205, (Y(p) - .905) * .85))
veins = lambda p: (lambda w, x, t: np.maximum(np.maximum(hero.sheet(p) - .0115, w + .056), np.maximum(least(*[np.abs(x - .05 - k * t) - .0034 for k in (.10, .26, .42)]), np.maximum(t - .46, .14 - t))))(*wing_(p))
MOTH = lambda v: V(0, 1.350, .017) + (v - V(0, 1.595, .006)) * V(.84, .86, .86)
moved = lambda i, f: note(lambda: (lambda m: (f(m[0]).astype(np.float32), *m[1:]))(JOBS[i]()))
# ---- weapons, measured on Rook's hand ------------------------------------------------------------------------
BX, HY = people.BX, 1.512
def sabre_(p, r=0.): x, z = X(p) - BX, -Z(p); t = np.clip((z - .14) / .84, 0, 1); mid = .10 * t ** 2 - .035 * t; w = .034 * np.abs(np.sin(np.pi * np.clip(t * .80 + .20, 0, 1))) ** .6 + .002; return np.maximum(np.abs(x - mid) - w - .010 * (np.abs(((t * 9 + (x - mid) * 14) % 1) - .5) < .13) * (x < mid) * -1 - r, np.maximum(.14 - z, z - .98)), x - mid, w, t
sabre = lambda p: (lambda f, x, w, t: np.maximum(f, np.abs(Y(p) - HY) - .0085 * np.clip(1.25 - np.abs(x) / w, .2, 1)))(*sabre_(p)); sabre_gold = lambda p: (lambda f, x, w, t: least(np.maximum(np.maximum(np.abs(x) - .0040, np.abs(Y(p) - HY) - .0110), np.maximum(-t + .02, t - .80)), np.maximum(np.abs(np.hypot(x, (t - .86) * .84) - .017) - .0045, np.abs(Y(p) - HY) - .0100), np.maximum(np.hypot(X(p) - BX, (Y(p) - HY)) - .050 - .010 * np.cos(np.arctan2(Y(p) - HY, X(p) - BX) * 5), np.abs(Z(p) + .130) - .007)))(*sabre_(p))
sabre_grip = lambda p: least(cap(p, (BX, HY, .11), (BX, HY, -.13), .0150) - .002 * np.sin(Z(p) * 260 + X(p) * 90), L(p - V(BX, HY, .118)) - .021)
glaive_pole = lambda p: least(cap(p, (BX, HY, .52), (BX, HY, -.72), .0140, .0140), cap(p, (BX, HY, -.66), (BX, HY, -.74), .021, .021), cap(p, (BX, HY, .52), (BX, HY, .60), .018, .003))
def blade_(p): x, z = X(p) - BX, -Z(p) - .72; r = np.hypot(x + .10, (z - .10) * .62); return np.maximum(np.maximum(r - .205, .125 - np.hypot(x + .175, (z - .13) * .66)), np.maximum(-.02 - z, -.055 - x)), x, z
glaive = lambda p: (lambda f, x, z: least(np.maximum(f, np.abs(Y(p) - HY) - np.clip(-f * .22, .0012, .0085)), np.maximum(np.maximum(np.hypot(x + .045, z - .045) - .062, .040 - np.hypot(x + .075, z - .070)), np.abs(Y(p) - HY) - .006)))(*blade_(p))
glaive_mark = lambda p: (lambda f, x, z: np.maximum(np.maximum(np.maximum(f + .018, -f - .027), np.abs(Y(p) - HY) - .0098), .02 - z))(*blade_(p)); glaive_wrap = lambda p: least(*[np.maximum(np.hypot(X(p) - BX, Y(p) - HY) - .0180 - .002 * np.sin(Z(p) * 240), np.abs(Z(p) - c) - h) for c, h in ((0, .10), (-.56, .045), (.36, .04))])

def hair(sample, onto, skip, only=None):                        # another sample's hair, moved to this head; its picture places come along
    j, blob, _ = read_vrm(sample); head = V(*skeleton(j)[2][2]); vs, ns, ts, uv, n = [], [], [], [], 0
    for m in j["meshes"]:
        for k, q in enumerate(m["primitives"]):
            name = j["materials"][q["material"]]["name"]
            if "HAIR" not in name or name.endswith(skip): continue
            i = accessor(j, blob, q["indices"]).ravel().astype(int); keep, i = np.unique(i, return_inverse=True); a = q["attributes"]
            if only and not only(k, accessor(j, blob, a["POSITION"])[keep]): continue
            vs.append(accessor(j, blob, a["POSITION"])[keep]); ns.append(accessor(j, blob, a["NORMAL"])[keep]); uv.append(accessor(j, blob, a["TEXCOORD_0"])[keep]); ts.append(i.reshape(-1, 3) + n); n += len(keep)
    return lambda s, d: (((np.concatenate(vs) - head) * V(*s) + onto + V(*d)).astype(np.float32), np.concatenate(ns), np.concatenate(ts), np.concatenate(uv))
CHEST = ("fur", "clasp", "yoke", "cape", "cape_band", "strap", "studs", "ruff", "wing", "wing_rim", "veins", "spot", "spot_in", "spot_dot")
def weigher(B, body=None):
    hip, knee = B[0][2][1], B[5][2][1]; elbow = abs(B[9][2][0])
    def weights(part, v):
        W = np.zeros((len(v), len(B)), np.float32); x, y, z = v.T; r = np.clip(.5 + x / .10, 0, 1)
        if body and part in ("strap", "studs"): return four(body.follow(v, B))
        if part == "strands": k = np.clip((B[2][2][1] - .10 - y) / .22, 0, .8); W[:, 2] = 1 - k; W[:, 1] = k
        elif part.startswith("m_"): W[:, 2] = 1
        elif part[-2:] in ("_l", "_r"): W[:, 5 if part[-1] == "l" else 6] = 1
        elif part.startswith("arm"): W[:, 9] = x < 0; W[:, 10] = x >= 0
        elif part in CHEST: W[:, 1] = 1
        else: t = np.clip((hip - .02 - y) / (hip - knee), 0, 1) * .45; W[:, 0] = 1 - t; W[:, 3] = t * (1 - r); W[:, 4] = t * r
        return four(W)
    return weights
CAST = {"stag": ("Sakurada_Fumiriya", (36, 30, 38), (128, 112, 128), (38, 30, 36), (150, 128, 128), (92, 20, 16), (255, 150, 92)),
        "peacock": ("HairSample_Male", (24, 26, 52), (96, 104, 158), (34, 32, 44), (136, 130, 146), (70, 44, 10), (255, 222, 110)),
        "moth": ("Darkness_Shibu", (24, 18, 38), (98, 76, 124), None, None, (84, 18, 60), (255, 150, 220))}
def main(folder, names):
    F = pathlib.Path(folder); files = []; read = {}
    for who in names:
        if who == "tools": continue
        sample = CAST[who][0]; j, blob, img = read_vrm(F / f"{sample}.vrm"); B = skeleton(j); read[who] = (j, blob, img); head = V(*B[2][2]); T = {}
        lo, hi = head + V(-.26, -.10, -.27), head + V(.26, .44, .24); put = lambda f, h, *a, **k: mesh(on(f, *a, **k), lo, hi, h, .3)
        if who == "stag":
            at = (head + V(-.112, .135, -.052), (-1., .22, -.95), (-.16, 1, .10), 1.12); back = ((-.46, .44, -.10), (.46, 1.60, .46)); hip = ((-.30, .66, -.24), (.22, 1.24, .20)); arms = [((-.61, 1.46, -.08), (-.39, 1.60, .07)), ((.39, 1.46, -.08), (.61, 1.60, .07))]
            T = {"strands": hair(F / "Vita.vrm", head, "_03")((1.06, 1.04, 1.04), (0, .006, -.006)), "m_mask": put(stag_mask, .0032, *at), "m_paint": put(stag_paint, .0028, *at), "m_ear": put(stag_ear, .0036, *at), "m_antler": put(antlers, .0036, *at), "m_ring": put(antler_rings, .0036, *at),
                 "fur": mesh(fur, (-.26, 1.46, -.22), (.26, 1.68, .20), .0046, .25), "cape": hang(mesh(cape, *back, .0050), 1.44), "cape_band": hang(mesh(cape_band, *back, .0042), 1.44), "strap": mesh(cross, (-.19, 1.14, -.17), (.19, 1.57, .15), .005), "studs": mesh(studs, (-.19, 1.14, -.17), (.19, 1.57, .02), .0036),
                 "belt": mesh(belt, (-.2, 1.06, -.18), (.2, 1.21, .16), .005), "buckle": mesh(buckle, (-.05, 1.12, -.19), (.05, 1.22, -.13), .0038), "sash": mesh(sashes, *hip, .0050), "arm": split(bracer, arms, .0042), "arm_rim": split(bracer_rim, arms, .0036)} | pair("boot", boot, (-.06, .06, -.08), (.17, .44, .17), .006) | pair("shin", shin, (-.05, .12, -.13), (.17, .52, .04), .0045) | pair("rim", shin_rim, (-.05, .30, -.13), (.17, .52, .04), .0036)
        if who == "peacock":
            tail = ((-.36, .20, .04), (.36, 1.05, .46)); hip = ((-.34, .68, -.30), (.34, 1.06, .28)); body = Body(F / f"{sample}.vrm"); hero.BODY = body; hero.fit(body, boot); left = ((-.36, 1.37, -.13), (-.06, 1.51, .13)); arms = [((-.59, 1.26, -.12), (-.36, 1.54, .11)), ((.36, 1.26, -.12), (.59, 1.54, .11))]
            CLOTH = body.only((body.weight('Hand', 'Arm', 'Head', 'Leg') < .5) & (body.p[:, 1] > .9)).skin((-.24, .98, -.24), (.24, 1.46, .20), fill=.05, h=.0065, soft=2.2); band = lambda p: (X(p) - .125) * .776 + (Y(p) - 1.415) * -.630
            from scipy.spatial import cKDTree
            FACE = Body(F / f"{sample}.vrm", ("HAIR", "Eye", "FaceMouth", "FaceBrow", "CLOTH", "AccessoryNeck")); FACE = FACE.only((np.abs(FACE.p[:, 0] - head[0]) < .087) & (FACE.p[:, 2] < head[2] + .03)); tree = cKDTree(FACE.p); far_from = lambda p: tree.query(p)[0].astype(np.float32); FACE = FACE.skin(head + V(-.12, -.12, -.17), head + V(.12, .10, .06), fill=.03, h=.0035, soft=2.4); near = (head + V(-.115, -.085, -.165), head + V(.115, .05, .02))
            low = lambda f: lambda p: f(p + V(0, hero.DROP, 0))
            T = {"strands": hair(F / "Sendagaya_Shino.vrm", head, "_02")((1.05, 1.04, 1.06), (0, .012, -.004)), "m_cloth": mesh(lambda p: cloth_mask(p, FACE, head, far_from), *near, .0026), "m_hem": mesh(lambda p: cloth_hem(p, FACE, head, far_from), *near, .0022),
                 "tail0": hang(mesh(plumes((2, 3)), *tail, .0050), .92), "tail1": hang(mesh(plumes((0, 1, 4)), *tail, .0050), .92), "tail_rim": hang(mesh(plume_rim, *tail, .0044), .92), "tail_eye": hang(mesh(lambda p: plume_eye(p, .022, .042, .0090), *tail, .0042), .92), "tail_dot": hang(mesh(lambda p: plume_eye(p, -1, .023, .0100), *tail, .0042), .92), "tail_quill": hang(mesh(quill, *tail, .0040), .92),
                 "tasset": hang(mesh(tassets, *hip, .0060), .95), "belt": mesh(low(hero.wide_belt), (-.23, .93, -.21), (.23, 1.08, .18), .005), "buckle": mesh(low(hero.buckle), (-.05, .98, -.20), (.05, 1.08, -.15), .004),
                 "strap": mesh(lambda p: smax(np.abs(CLOTH(p) - .0085) - .0060, np.maximum(np.abs(band(p)) - .019, np.maximum(1.02 - Y(p), Y(p) - 1.425)), .004), (-.22, 1.00, -.22), (.22, 1.44, .17), .0048), "studs": mesh(lambda p: np.maximum(np.hypot(band(p), np.abs(((X(p) * .63 + Y(p) * .776) / .046) % 1 - .5) * .046) - .0085, np.maximum(np.abs(CLOTH(p) - .015) - .0050, np.maximum(np.maximum(1.05 - Y(p), Y(p) - 1.39), Z(p)))), (-.22, 1.00, -.22), (.22, 1.44, .02), .0036), "sash": mesh(low(lambda p: sashes(p * V(.90, 1, .90) * V(-1, 1, 1))), (-.26, .52, -.26), (.32, 1.10, .22), .0050), "pauldron": mesh(hero.shoulder, *left, .0030), "pauldron_rim": mesh(hero.shoulder_edge, *left, .0026), "arm": split(hero.vambrace, arms, .0042), "arm_rim": split(hero.bands, arms, .0040)} | pair("boot", boot, (-.06, .06, -.08), (.17, .44, .17), .006) | pair("shin", hero.greave, (-.05, .14, -.13), (.17, .52, .03), .0045)
        if who == "moth":
            at = (head + V(0, .185, -.108), (0, .52, -1.), (0, 1, .52)); back = ((-.50, .38, -.10), (.50, 1.58, .46)); small = lambda f, lo, hi, h, top=1.27: hang(moved(mesh(f, lo, hi, h), MOTH), top); arms = [((-.53, 1.22, -.09), (-.33, 1.38, .09)), ((.33, 1.22, -.09), (.53, 1.38, .09))]
            slim_ = lambda d: {k: moved(i, lambda v, s=(-1 if k[-1] == "l" else 1): (v - V(s * .052, 0, .045)) * V(.88, 1.0, .88) + V(s * .052, .008, .030)) for k, i in d.items()}
            T = {"m_mask": put(moth_mask, .0030, *at, s=1.12), "m_eye": put(moth_eye, .0032, *at, s=1.12), "m_feeler": put(feelers, .0026, *at, s=1.12), "ruff": moved(mesh(fur, (-.26, 1.46, -.22), (.26, 1.68, .20), .0046, .25), lambda v: MOTH(v * V(.90, 1, .92) + V(0, .012, 0))),
                 "wing": small(wing, *back, .0050), "wing_rim": small(wing_rim, *back, .0044), "veins": small(veins, *back, .0042), "spot": small(spot(.040, .066, .0125), *back, .0042), "spot_in": small(spot(.016, .040, .0125), *back, .0042), "spot_dot": small(spot(-1, .016, .0135), *back, .0042), "clasp": moved(mesh(lambda p: np.maximum(np.minimum(np.hypot(np.abs(X(p)) * .8 - .016, Y(p) - 1.452 - .5 * np.abs(X(p))) - .015, np.hypot(X(p) * 2.2, Y(p) - 1.440) - .026), np.abs(Z(p) + .172) - .008), (-.06, 1.40, -.20), (.06, 1.53, -.15), .0032), lambda v: MOTH(v) + V(0, -.030, .004)),
                 "arm": split(lambda p: bracer(p, 1.297, .002, .044, .425, .075), arms, .0042), "arm_rim": split(lambda p: bracer_rim(p, 1.297, .002, .044, (.356, .494)), arms, .0036)} | slim_(pair("boot", boot, (-.06, .06, -.08), (.17, .44, .17), .006) | pair("shin", shin, (-.05, .12, -.13), (.17, .52, .04), .0045) | pair("rim", shin_rim, (-.05, .30, -.13), (.17, .52, .04), .0036))
        files.append((OUT / f"{who}_gear.glb", T, B, weigher(B, body if who == "peacock" else None)))
    if "tools" in names:
        S, G = ((.60, 1.45, -1.02), (.80, 1.575, .15)), ((.50, 1.48, -1.10), (.83, 1.545, .63)); files.append((OUT / "raider_tools.glb", {"sabre": mesh(sabre, *S, .0036), "sabre_gold": mesh(sabre_gold, *S, .0032), "sabre_grip": mesh(sabre_grip, *S, .0040), "glaive": mesh(glaive, *G, .0040), "glaive_mark": mesh(glaive_mark, *G, .0034), "glaive_pole": mesh(glaive_pole, *G, .0040), "glaive_wrap": mesh(glaive_wrap, *G, .0040)}, WEAR, wear))
    import multiprocessing as mp
    want = sorted({i for f in files for i in f[1].values() if isinstance(i, int)})
    with mp.get_context("fork").Pool(4) as pool: done = dict(zip(want, pool.map(run, want, 1)))
    for path, parts, rig, how in files:
        parts = {k: done[i] if isinstance(i, int) else i for k, i in parts.items()}; empty = [k for k, m in parts.items() if not len(m[2])]; assert not empty, (path.name, empty); write_glb(path, "Gear", parts, rig, how)
    for who, (j, blob, img) in read.items():
        _, a, b, c, d, e, f = CAST[who]; name = lambda end: [n for n in img if n.endswith(end)][0]; save = lambda im, to: im.resize((1024, 1024), Image.LANCZOS).save(OUT / f"{who}_{to}.png"); top = name(("Tops_01", "Onepiece_01")); drop = {top, name("Shoes_01"), *[n for n in img if "EyeIris" in n]}
        cloth = read_vrm(F / "HairSample_Female.vrm")[2]["F00_002_01_Tops_01"] if who == "moth" else img[top]                      # the plain dress has the same cut and clean folds
        pic = tint(cloth, a, b, 1.25 if who != "moth" else 1.)
        if who == "moth":                              # the berries and leaves on the sample's own dress, as pale embroidery
            t = np.asarray(img[top].convert("RGB")).astype(np.float32); at_y = np.arange(len(t))[:, None] / len(t); red = np.clip((t[..., 0] - 2.4 * t[..., 1] - 25) / 20, 0, 1) * (t[..., 0] > 1.5 * t[..., 2]) * (t.max(-1) < 170) * (at_y > .66); lace = (np.abs(at_y - .925) < .006) | (np.abs(at_y - .905) < .0025)
            from PIL import ImageFilter
            k = np.asarray(Image.fromarray((np.maximum(red, lace) * 255).astype(np.uint8)).filter(ImageFilter.MedianFilter(5))).astype(np.float32)[..., None] / 255; px = np.asarray(pic.convert("RGBA").resize(img[top].size)).astype(np.float32); px[..., :3] = px[..., :3] * (1 - k) + V(214, 150, 164) * k; pic = Image.fromarray(px.astype(np.uint8))
        save(pic, "top"); save(tint(img[name("Shoes_01")], (34, 26, 32), (150, 116, 112), 1.6), "boots"); tint(img[[n for n in img if "EyeIris" in n][0]], e, f, 1.9).save(OUT / f"{who}_iris.png")
        if c: save(tint(img[name("Bottoms_01")], c, d, 1.6), "trousers"); drop.add(name("Bottoms_01"))
        if who != "moth": read_vrm(F / ("Vita.vrm" if who == "stag" else "Sendagaya_Shino.vrm"))[2]["F00_000_Hair_00_01"].convert("RGBA").save(OUT / f"{who}_hair.png")
        slim(j, blob, drop, f"{who}_body.glb")
if __name__ == "__main__": main(sys.argv[1], sys.argv[2:] or ["stag", "peacock", "moth", "tools"])

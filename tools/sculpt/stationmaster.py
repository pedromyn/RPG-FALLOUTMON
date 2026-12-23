"""Dresses the Stationmaster, who leads the soldiers from the clock hall: the only one of them who shows a face.

An old man with long white hair and a long white beard, in plain glasses: a midnight blue greatcoat cut like the soldiers' own, a wine-red cape with the city's clock on its back, and the minute hand of a tower clock for a greatsword.
The body and face are the hero's CC0 VRoid sample; the hair, beard and glasses are sculpted.
Usage: python tools/sculpt/stationmaster.py <folder with the .vrm samples> [body] [gear] [tools]      (all of them by default)
"""
import sys
import soldiers as S
from soldiers import *
from raiders import hang, least
from newcomers import rope
import hero, people
WHO, SAMPLE = "stationmaster", "HairSample_Male"
low = lambda f: lambda p: f(p + V(0, hero.DROP, 0))          # shapes given in Rook's measures
# ---- the coat -----------------------------------------------------------------------------
CK = (.985, .26, (.166, .142), (.285, .275))
skirt = lambda p: shell(p, *CK, 7, .040, .0075, .10)[0]
def skirt_line(p): _, e, th, t = shell(p, *CK, 7, .040, .0075, .10); return np.maximum(np.abs(e) - .0115, np.maximum(least(np.abs(Y(p) - .325) - .0120, np.abs(Y(p) - .352) - .0040, np.abs(np.abs(th) - .125) * .2 - .0050), np.maximum(.27 - Y(p), (.105 - np.abs(th)) * .15)))
BUTTONS = [(s * (.052 + .10 * max(y - 1.25, 0)), y) for s in (-1, 1) for y in (1.065, 1.135, 1.205, 1.275, 1.345)]
def badge_ink(p):                              # ten past six, like every clock in the city, seen from the front
    a, b = X(p) - .112, Y(p) - 1.372; q = np.stack([a, b, 0 * a], -1); r = np.hypot(a, b); th = np.arctan2(a, b); u = ((th / 1.5708 + .5) % 1 - .5) * 1.5708 * r
    return np.maximum(np.abs(np.where(Z(p) < 0, S.SKIN(p) - .030, 9.)) - .0085, least(cap(q, (0, 0, 0), (-.0185, .0105, 0), .0032, .0022), cap(q, (0, 0, 0), (.0015, -.0145, 0), .0040, .0028), np.maximum(np.abs(u) - .0018, np.abs(r - .0255) - .0028)))
cuff = lambda p: smax(layer(p, .021, .0095), np.abs(np.abs(X(p)) - .535) - .058, .005)
cuff_line = lambda p: smax(layer(p, .026, .0085), least(np.abs(np.abs(X(p)) - .480), np.abs(np.abs(X(p)) - .500)) - .0050, .002)
def board(p, grow=0.):                         # shoulder boards
    a = np.abs(X(p)); return smax(smax(layer(p, .026, .0080), np.maximum(np.abs(a - .165) - .060, np.abs(Z(p) - .004) - .040 + grow), .005), 1.40 - Y(p), .004)
board_line = lambda p: np.maximum(smax(layer(p, .030, .0080), np.maximum(np.abs(np.abs(X(p)) - .165) - .062, np.abs(Z(p) - .004) - .042), .004), np.maximum(1.40 - Y(p), .034 - np.maximum(np.abs(Z(p) - .004), np.abs(np.abs(X(p)) - .165) - .020)))
def fringe(p): a = np.abs(X(p)); k = np.abs(((Z(p) / .013) % 1) - .5); return smax(smax(layer(p, .022, .0110 - .008 * k), np.maximum(np.abs(a - .243) - .026, np.abs(Z(p) - .004) - .050), .004), 1.33 - Y(p), .004)
CORD = [[(-.150, 1.440, -.060), (-.135, 1.330, -.165), (-.085, 1.255, -.182), (-.052, 1.275, -.168)], [(-.165, 1.440, -.060), (-.160, 1.290, -.158), (-.095, 1.205, -.180), (-.052, 1.275, -.168)]]
def cords(p):
    q = np.stack([X(p), Y(p), np.where(Z(p) < 0, SKIN_(p), 9.)], -1); return least(*[rope(q, [(x, y, .030) for x, y, _ in c], [.0072, .0072], .004, 6) for c in CORD]) + .0012 * np.sin((X(p) + Y(p)) * 420)
SKIN_ = lambda p: S.SKIN(p)
neck = lambda f: lambda p: f(p + V(0, .020, 0))
throat = lambda f: lambda p: smax(neck(f)(p), .012 - np.maximum(np.maximum(np.abs(X(p)) - .080, Z(p) + .02), 1.440 - Y(p)), .006)      # open under the beard, or it pokes through when the head bows
def mantle_cut(p): x = np.abs(X(p)); return np.maximum(np.maximum(1.235 + .020 * np.cos(X(p) * 14) - Y(p), x - .262), np.maximum(-.012 - Z(p) - .10 * np.clip(x - .10, 0, 1), Y(p) - 1.482))
mantle = lambda p: smax(layer(p, .036, .0070), mantle_cut(p), .005)
mantle_line = lambda p: np.maximum(np.maximum(layer(p, .039, .0078), mantle_cut(p) - .001), np.minimum(-.013 - mantle_cut(p), np.abs(mantle_cut(p) + .026) - .0035) + 9 * (Y(p) > 1.462))
# ---- the cape and the clock on it ------------------------------------------------------------
def cape_(p): x, y = X(p), Y(p); t = np.clip(1.50 - y, 0, 1.3); return np.maximum(np.maximum(np.abs(x) - .175 - t * .21, y - 1.555 + .25 * np.abs(x)), .455 + .10 * np.abs(x) ** 1.5 + .008 * np.cos(x * 60) - y)
cape = lambda p: smax(hero.sheet(p) - .0080, cape_(p), .006)
on_cape = lambda p, d, t=.0125: np.maximum(hero.sheet(p) - t, d)
cape_line = lambda p: on_cape(p, np.maximum(cape_(p) - .002, np.minimum(-cape_(p) - .020, np.abs(cape_(p) + .036) - .0045)) + 9 * (Y(p) > 1.46))
MID, R = 1.03, .182
def dial(p): return X(p), (Y(p) - MID) * .97
def cape_dial(p):                              # rings, twelve marks and the two hands at ten past six, seen from behind
    x, y = dial(p); r = np.hypot(x, y); a = np.arctan2(x, y); u = ((a / .5236 + .5) % 1 - .5) * .5236 * r; q = np.stack([x, y, 0 * x], -1)
    big = np.abs(((a / 1.5708 + .5) % 1 - .5) * 1.5708 * r) - .012; marks = np.maximum(np.minimum(np.abs(u) - .0055, big), np.abs(r - R * .80) - .020); arms = least(cap(q, (0, 0, 0), (.095, .055, 0), .0130, .0060), cap(q, (0, 0, 0), (-.008, -.078, 0), .0150, .0075), r - .022)
    rays = np.maximum(np.abs(((a / .2618) % 1 - .5) * .2618 * r) - .010 * np.clip((R + .060 - r) / .05, 0, 1), np.abs(r - R - .034) - .024); return on_cape(p, least(np.abs(r - R) - .0085, marks, arms, rays), .0130)
# ---- the head ------------------------------------------------------------------------------
def lens_at(p, eye): return p - V(*eye)
SCALP = None                                   # his bare head, taken from the body
def hairline(p): a = np.arctan2(np.abs(X(p)), -(Z(p) - .008)); return np.interp(a, [0, .18, .45, .80, 1.05, 1.25, 1.42, 1.62, 1.85, 2.3, 3.15], [1.680, 1.690, 1.700, 1.692, 1.664, 1.612, 1.596, 1.634, 1.606, 1.560, 1.530]).astype(np.float32)
def comb(p): a = np.arctan2(X(p), Y(p) - 1.592); return a, .0016 * np.sin(a * 34) + .0011 * np.sin(a * 61 + 1.3) + .0008 * np.sin(a * 97 + 2)      # every strand runs from the brow to the ribbon
def swept(p):                                  # combed straight back, high over the brow
    a, g = comb(p); top = np.clip((Y(p) - 1.655) / .07, 0, 1); vol = .011 + top * (.013 + .012 * np.clip(-Z(p) / .07, 0, 1)); d = SCALP(p) - vol - g * (.7 + 1.1 * top); d = smax(d, (hairline(p) - Y(p)) * .75, .010); return smin(d, ell(p, (0, 1.594, .100), (.044, .036, .034)) - g, .025)
def fall(p):                                   # long and loose, down over the cape
    y = Y(p); w = np.interp(y, [1.08, 1.12, 1.20, 1.34, 1.48, 1.58, 1.66], [.030, .070, .108, .132, .122, .100, .070]); z = np.interp(y, [1.08, 1.20, 1.32, 1.42, 1.50, 1.58, 1.66], [.262, .240, .214, .196, .160, .098, .060]); t = np.interp(y, [1.08, 1.30, 1.50, 1.60], [.012, .024, .038, .050]); x = X(p)
    k = x + .012 * np.sin(y * 17 + x * 9); g = .0050 * np.abs(np.sin(k * 62)) + .0026 * np.sin(k * 131 + 1) + .0014 * np.sin(k * 210); tip = 1.10 + .035 * np.abs(np.sin(x * 31 + 1)) + 2.2 * x * x
    return smax((np.hypot(x / w, (Z(p) - z + 1.6 * x * x) / t) - 1) * t * .75 + g - .003, np.maximum(tip - y, y - 1.66), .012)
def side(p):                                   # a lock in front of each shoulder
    q = sx(p); y = Y(p); return least(rope(q, [(.092, 1.655, -.018), (.108, 1.590, -.012), (.124, 1.515, -.040), (.134, 1.430, -.118), (.128, 1.330, -.158), (.118, 1.235, -.168)], [.014, .021, .024, .022, .015, .001], .014, 8), rope(q, [(.096, 1.640, -.002), (.116, 1.570, .012), (.142, 1.500, -.020), (.154, 1.440, -.095), (.150, 1.370, -.138)], [.012, .018, .018, .014, .001], .012, 7)) - .0024 * np.sin(np.arctan2(X(q) - .13, Z(q) + .1) * 11 + y * 20)
locks = lambda p: least(smin(swept(p), fall(p), .03), side(p))
CHEEK = ([0, .018, .030, .046, .064, .080, .100], [1.5405, 1.5410, 1.5480, 1.5560, 1.5680, 1.5800, 1.5900])
def beard(p):
    x, y = np.abs(X(p)), Y(p); on = smax(SCALP(p) - .0025 - .0095 * np.clip((1.592 - y) / .05, 0, 1) - .006 * np.clip((1.56 - y) / .05, 0, 1), np.maximum((y - np.interp(x, *CHEEK)) * .7, Z(p) - .018), .006)
    c = np.interp(y, [1.13, 1.22, 1.32, 1.42, 1.50, 1.56], [-.176, -.190, -.190, -.170, -.120, -.085]); w = np.interp(y, [1.13, 1.18, 1.26, 1.36, 1.46, 1.53, 1.56], [.004, .024, .050, .068, .074, .068, .050]); t = np.interp(y, [1.13, 1.26, 1.42, 1.53], [.006, .024, .040, .040])
    k = X(p) + .010 * np.sin(y * 24 + X(p) * 14); g = .0042 * np.abs(np.sin(k * 78)) + .0020 * np.sin(k * 170 + 1); hang_ = smax((np.hypot(X(p) / w, (Z(p) - c) / t) - 1) * np.minimum(t, w) * .75 + g + .008, np.maximum(y - 1.536, 1.135 - y), .012); return smin(on + g * .5, hang_, .018)
def tache(p):                                  # a moustache that runs down into the beard
    q = sx(p); s = np.where(Z(p) < 0, 1, 9); return (rope(q, [(.004, 1.5640, -.1215), (.016, 1.5630, -.1215), (.034, 1.5540, -.1140), (.048, 1.5330, -.1080), (.053, 1.5050, -.1140), (.048, 1.4650, -.1360)], [.0050, .0080, .0095, .0090, .0065, .0008], .006, 8) - .0012 * np.sin(np.arctan2(Y(q) - 1.62, X(q)) * 46)) * s
def brow(p): q = sx(p); d = np.abs(SCALP(q) - .004); return np.where(Z(p) < 0, np.maximum(d - .0050, np.interp(X(q), [.010, .014, .030, .046, .058, .064], [.004, -.0052, -.0060, -.0048, -.0014, .006]).astype(np.float32) + np.abs(Y(q) - 1.6495 - .22 * np.clip(X(q) - .012, 0, .032) + .30 * np.clip(X(q) - .044, 0, 1))) + .0008 * np.sin((X(q) - Y(q)) * 700), 9.)
STRANDS = [  # x at the chin, the middle and the tip, y of the tip, how far out in front, thickness
    (.000, .006, .010, 1.105, .012, .021), (.024, .030, .020, 1.150, .008, .020), (-.022, -.026, -.012, 1.135, .009, .020), (.044, .054, .042, 1.215, .000, .018), (-.044, -.054, -.044, 1.200, .000, .018), (.060, .070, .064, 1.300, -.012, .015), (-.060, -.070, -.062, 1.290, -.012, .015)]
def strands(p):                                # the beard's own locks, each with its wave and its length
    d = 9.
    for i, (a, m, e, low_, out, t) in enumerate(STRANDS):
        w = .007 * (-1) ** i; ys = np.interp([0, .25, .5, .75, 1], [0, 1], [1.532, low_]); d = np.minimum(d, rope(p, [(a, ys[0], -.110 - out * .4), (a * .5 + m * .5 + w, ys[1], -.164 - out), (m - w, ys[2], -.190 - out), (m * .5 + e * .5 + w, ys[3], -.198 - out), (e, ys[4], -.188 - out)], [t * .72, t * .86, t * .88, t * .66, .0010], .006, 9))
    return d - .0010 * np.sin(np.arctan2(X(p), Z(p) + .16) * 40 + Y(p) * 30)
beard_ = lambda p: least(strands(p), tache(p), brow(p))
# ---- plain glasses ------------------------------------------------------------------------------
EYE = (.0340, 1.6205, -.1235)
def glasses(p):
    q = sx(p); x, y = X(q) - EYE[0], Y(q) - EYE[1]; z = Z(q) - EYE[2] - 5.0 * np.clip(X(q) - .02, 0, 1) ** 2; r = np.hypot(np.maximum(np.abs(x) - .011, 0), np.maximum(np.abs(y) - .007, 0)) - .0125
    return least(np.hypot(r, z) - .0028, rope(q, [(0, 1.6245, -.1290), (.006, 1.6235, -.1275), (.0110, 1.6205, -.1240)], [.0027, .0027], .001, 5), rope(q, [(.0575, 1.6230, -.1165), (.0790, 1.6235, -.0960), (.0935, 1.6235, -.0200), (.0960, 1.6180, .0080)], [.0027, .0024], .001, 6))
# ---- the minute hand, measured on Rook's hand ----------------------------------------------------
def minute_(p):                                # the flat shape: hub, waist, a pierced spade and a long point
    x, z = np.abs(X(p) - people.BX), -Z(p); w = np.interp(z, [.14, .24, .42, .60, .70, .80, .92, 1.02, 1.10, 1.40, 1.52], [.020, .034, .026, .022, .034, .086, .104, .074, .046, .016, .001]).astype(np.float32); d = np.maximum((x - w) * .8, np.maximum(.13 - z, z - 1.52)); d = np.minimum(d, np.hypot(x, z - .27) - .078)
    holes = least(np.hypot(x, z - .27) - .040, np.hypot((x - .038) * 1.25, (z - .905) * .62) - .032 * np.clip(1.0, 0, 1), np.maximum(np.hypot(x - .115, z - .735) - .034, 0)); return np.maximum(d, -holes), x, z
minute = lambda p: (lambda f, x, z: np.maximum(f, np.abs(Y(p) - HY) - np.clip(-f * .55, .0014, .0100)))(*minute_(p))
def minute_gold(p):
    f, x, z = minute_(p); y = np.abs(Y(p) - HY); scroll = np.maximum(np.abs(np.hypot(x - .046, z - .690) - .028) - .0080, .01 - x); return least(np.maximum(np.abs(np.hypot(x, z - .27) - .062) - .013, y - .0165), np.maximum(scroll, y - .0110), np.maximum(np.maximum(x - .0050, y - .0135), np.maximum(.36 - z, z - 1.30)), np.maximum(np.hypot(x, z - 1.075) - .022, y - .0150), L(p - V(people.BX, HY, .315)) - .032, np.maximum(np.maximum(np.abs(x - .055) - .060, np.abs(z - .125 - .25 * x) - .013), y - .016))
minute_grip = lambda p: cap(p, (people.BX, HY, -.13), (people.BX, HY, .30), .0165) - .0022 * np.sin(Z(p) * 230 + np.arctan2(X(p) - people.BX, Y(p) - HY))

def main(folder, names):
    F = pathlib.Path(folder); sample = F / f"{SAMPLE}.vrm"; j, blob, img = read_vrm(sample); files = []
    if "gear" in names:
        B = bones(j); head = V(*B[2][2]); body = Body(OUT / "hero_body.glb"); wt = S.weigher(B, body)
        dressed = body.only((body.p[:, 1] > .84) & (body.weight("Hand", "Neck", "Head", "Thumb", "Index", "Middle", "Ring", "Little") < .6)); S.SKIN = dressed.skin((-.64, .86, -.22), (.64, 1.52, .22), fill=.05, h=.0075, soft=2.2)
        global SCALP; bare = Body(sample, ("HAIR", "Eye", "FaceMouth", "FaceBrow", "CLOTH", "AccessoryNeck")); SCALP = bare.only((bare.p[:, 1] > 1.49) & (np.abs(bare.p[:, 0]) < .083)).skin((-.13, 1.49, -.17), (.13, 1.80, .16), fill=.05, h=.0055, soft=2.4)
        T = ((-.27, .88, -.24), (.27, 1.53, .22)); A = ((-.62, .88, -.24), (.62, 1.53, .22)); arms = [((-.62, 1.30, -.12), (-.24, 1.50, .12)), ((.24, 1.30, -.12), (.62, 1.50, .12))]; K = ((-.33, .20, -.33), (.33, 1.0, .33)); up = lambda f, h=.0040: mesh(f, *T, h)
        back = ((-.47, .28, -.12), (.47, 1.46, .46)); hung = lambda f, h: hang(mesh(low(f), *back, h), 1.30)
        badge = {k: mesh(lambda p, k=k: clock(p, .112, 1.372, .030, k), (.06, 1.32, -.26), (.165, 1.425, -.02), .0026, .5) for k in ("clock", "clock_rim")} | {"clock_ink": mesh(badge_ink, (.06, 1.32, -.26), (.165, 1.425, -.02), .0024, .5)}
        parts = badge | {"locks": mesh(locks, (-.20, 1.05, -.21), (.20, 1.81, .31), .0040, .3), "beard": mesh(beard_, (-.12, 1.10, -.26), (.12, 1.68, .04), .0032, .35), "beard_deep": mesh(beard, (-.12, 1.10, -.26), (.12, 1.68, .04), .0036, .3),
            "jacket": mesh(jacket, *A, .0058, .25), "collar": mesh(throat(high_collar), (-.15, 1.42, -.15), (.15, 1.60, .16), .0040), "collar_line": mesh(throat(collar_line), (-.15, 1.42, -.15), (.15, 1.60, .16), .0032), "cuffs": split(cuff, arms, .0045), "cuff_line": split(cuff_line, arms, .0036), "flapfront": up(flap), "flap_line": up(flap_line, .0036), "buttons": up(lambda p: dots(p, BUTTONS, .0130, .026), .0036),
            "skirt": mesh(skirt, *K, .0070), "skirt_line": mesh(skirt_line, *K, .0050), "belt": up(belt_), "buckle": up(buckle_, .0035), "board": split(board, [((-.29, 1.36, -.09), (-.08, 1.53, .09)), ((.08, 1.36, -.09), (.29, 1.53, .09))], .0040), "board_line": split(board_line, [((-.29, 1.36, -.09), (-.08, 1.53, .09)), ((.08, 1.36, -.09), (.29, 1.53, .09))], .0034), "fringe": split(fringe, [((-.30, 1.30, -.09), (-.19, 1.50, .09)), ((.19, 1.30, -.09), (.30, 1.50, .09))], .0034),
            "cords": up(cords, .0034), "mantle": mesh(mantle, (-.30, 1.18, -.12), (.30, 1.52, .26), .0050), "mantle_line": mesh(mantle_line, (-.30, 1.18, -.12), (.30, 1.52, .26), .0040), "cape": hung(cape, .0052), "cape_line": hung(cape_line, .0044), "cape_dial": hung(cape_dial, .0036), "boot_r": mesh(people.boot, (-.06, .06, -.08), (.17, .44, .17), .0060), "boot_l": mesh(lambda p: people.boot(p * V(-1, 1, 1)), (-.17, .06, -.08), (.06, .44, .17), .0060)}
        def weights(part, v):
            W = np.zeros((len(v), len(B)), np.float32); y = v[:, 1]
            if part == "locks": k = np.clip((1.58 - y) / .16, 0, .95); W[:, 2] = 1 - k; W[:, 1] = k; return four(W)
            if part.startswith("beard"): k = np.clip((1.50 - v[:, 1]) / .24, 0, .75); W[:, 2] = 1 - k; W[:, 1] = k; return four(W)
            if part == "glasses": W[:, 2] = 1; return four(W)
            if part.startswith("cape"): W[:, 1] = 1; return four(W)
            return wt(part, v)
        files.append((OUT / f"{WHO}_gear.glb", "Gear", parts, B, weights))
        files.append((OUT / f"{WHO}_glasses.glb", "Glasses", {"glasses": mesh(glasses, (-.11, 1.58, -.14), (.11, 1.66, .02), .0016, .4)}, B, weights))      # on their own, so the game can keep them from thinning out far away
    if "tools" in names:
        from wardrobe import WEAR, wear
        M = ((people.BX - .16, HY - .045, -1.56), (people.BX + .16, HY + .045, .38)); files.append((OUT / f"{WHO}_tools.glb", "Tools", {"minute": mesh(minute, *M, .0040), "minute_gold": mesh(minute_gold, *M, .0034), "minute_grip": mesh(minute_grip, *M, .0040)}, WEAR, wear))
    import multiprocessing as mp
    with mp.get_context("fork").Pool(4) as pool: done = pool.map(run, range(len(JOBS)), 1)
    for path, name, parts, rig, how in files:
        parts = {k: done[i] if isinstance(i, int) else i for k, i in parts.items()}; empty = [k for k, m in parts.items() if not len(m[2])]; assert not empty, empty; write_glb(path, name, parts, rig, how)
    if "body" in names:
        name = lambda end: [n for n in img if n.endswith(end)][0]; save = lambda im, to: im.resize((1024, 1024), Image.LANCZOS).save(OUT / f"{WHO}_{to}.png"); top, legs, shoes, iris = name(("Tops_01", "Onepiece_01")), name("Bottoms_01"), name("Shoes_01"), name("EyeIris_00") if [n for n in img if n.endswith("EyeIris_00")] else [n for n in img if "EyeIris" in n][0]
        save(tint(img[legs], (30, 36, 66), (92, 104, 150), 1.6), "trousers"); save(tint(img[shoes], (22, 24, 44), (120, 126, 160), 1.6), "boots"); tint(img[iris], (30, 62, 96), (150, 226, 255), 1.9).save(OUT / f"{WHO}_iris.png")
        slim(j, blob, {top, legs, shoes, *[n for n in img if "EyeIris" in n]}, f"{WHO}_body.glb")
if __name__ == "__main__": main(sys.argv[1], sys.argv[2:] or ["body", "gear", "tools"])

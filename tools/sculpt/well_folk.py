"""The people of Poco Fundo, the village in the dry well where the hero grew up: the father who leads it, and two villagers.

The owner decided on 26 December 2026 that the father leads the village and reads the sentence. Everything else here (the well's
rope round his waist, the painted lines for each year the water sank, the arm that burnt) is Claude's proposal, open to change.

home_father   the leader, keeper of the well's rope
home_carrier  a woman who carries water, with a jar on her back
home_potter   a young potter

Usage: python tools/sculpt/well_folk.py <folder with the samples> [names]. Needs what trainers.py needs.
Colours are in godot/showcase/well_folk.gd.
"""
import trainers as T
from trainers import *
from act2_trainers import sizes, off, shirt
from restorers import worn, bald, keep, skirts, FOLDER
from concord import robe, mantle, front_stole, flare
from wild_raiders import Coat, belt_, boots, slacks, stand, strand
from ascendants import surf, face_paint

HAIR = {"man": "HairSample_Male.vrm", "woman": "HairSample_Female.vrm"}

# ---- what they share -----------------------------------------------------------------------------------
def painted(P, on, name, lines, thick=.0030, h=.0042):
    """Lines of glaze on a part that is there already. lines(p) is the distance to them."""
    a = P[on]; P[name] = Part(lambda p: both(a.f(p) - thick, lines(p)), a.lo, a.hi, h, a.on, .3, hang=a.hang)
def waves(y, high, n, r=.0062, step=.026, rows=2):
    """Rows of small waves at the height y."""
    return lambda p: low(*[np.abs(Y(p) - y - k * step - high * sin(around(p) * n + k * 1.6)) - r * (1 - .25 * k) for k in range(rows)])
def wrapped(P, s, w, turns, name="rope", r=.0125, out=.034, tail=.0):
    """The well's rope, wound round the waist."""
    def f(p):
        th = around(p, -.008); d = s.skin(p) - out; y = Y(p) - w; q = 9.
        for k in range(turns): q = np.minimum(q, np.hypot(d, y - (k - (turns - 1) / 2) * r * 1.85 - .004 * sin(th * 2 + k)))
        return both(q - r - .0016 * sin(th * 60 + y * 260), np.abs(y) - turns * r * 1.15 - .004)
    P[name] = Part(f, (-.26, w - .07, -.26), (.26, w + .07, .24), .0046, "C_Hips", .35)
def jar(c, r, tall=1.25):
    """A round clay jar with a neck: body, band of glaze, water in its mouth."""
    c = V(*c); neck_ = r * tall * .86
    out = lambda p: (lambda q: smin(ell(q, (0, 0, 0), (r, r * tall * .92, r)), both(np.hypot(X(q), Z(q)) - r * .48, np.abs(Y(q) - neck_) - r * .24), r * .2))(at(p, *c)); lip = lambda p: (lambda q: np.hypot(np.hypot(X(q), Z(q)) - r * .50, Y(q) - neck_ - r * .24) - r * .10)(at(p, *c)); hole = lambda p: (lambda q: both(np.hypot(X(q), Z(q)) - r * .38, neck_ - r * .1 - Y(q)))(at(p, *c))
    box_ = (c - r * 1.35 * V(1, tall, 1), c + r * 1.35 * V(1, tall * 1.15, 1))
    return lambda p: smax(low(out(p), lip(p)), -hole(p), .003), lambda p: both(out(p) - .0030, low(np.abs(Y(p) - c[1] - r * .30) - r * .07, np.abs(Y(p) - c[1] - r * .08 - r * .09 * sin(np.arctan2(X(p) - c[0], Z(p) - c[2]) * 9)) - r * .035)), lambda p: (lambda q: both(np.hypot(X(q), Z(q)) - r * .40, np.abs(Y(q) - neck_ - r * .02) - r * .06))(at(p, *c)), box_

# ---- the father ----------------------------------------------------------------------------------------
def father(s):
    P = {}; hip, neck, h, arm = sizes(s); w = hip + .050; arm0 = s.at["R_LowerArm"]
    shirt(P, s, w, .010); Coat(P, s, lambda p: .020 + .060 * clip((Y(p) - w) / (neck - w), 0, 1) ** 1.3, w - .010, .400, out=.018, flare=.016)
    hem = lambda th: .235 + .05 * clip(1 - np.abs(th) / 1.2, 0, 1); skirts(P, w, hem, .34, .92, 1.0, 7, 1.04); painted(P, "tail", "glaze", waves(.345, .011, 18), .0034)
    slacks(P, s, .36, .010, .004); boots(P, s, lambda p: .42 + .030 * cos(np.arctan2(X(p) - .055, -Z(p) + .01)))
    wrapped(P, s, w + .014, 4, out=.043)
    # the band he wears as the leader: a line for each year, and the lines sink faster and faster
    front_stole(P, s, w, .062, .032, .40, flare(w), .046, 0 + 5); del P["stole_star"]; years = neck - .13 - np.cumsum(np.linspace(.018, .060, 15)); painted(P, "stole", "years", lambda p: np.min([np.abs(Y(p) - y) for y in years], 0) - .0042, .0022, .0030)
    mantle(P, s, .250, .038, 1, .030, gap=.052); stand(P, s, open_=.30, y1=.050, r=.080, flare=.42)
    # the clasp: a drop of the well's last water
    c = surf(s, 0, neck - .105, .046); drop = lambda q, r: smin(L(q) - r, cap(q, (0, r * .5, 0), (0, r * 2.1, 0), r * .72, .001), r * .35); DB = (c - .06, c + .07); P["drop"] = Part(lambda p: drop(at(p, *c), .0135), *DB, .0026, "C_UpperChest", .5); P["cord"] = Part(lambda p: low(*[rope(p, [surf(s, x * .098, neck - .035, .060), surf(s, x * .050, neck - .066, .058), c + V(0, .026, .002)], (.0036, .0036), n=6) for x in (-1, 1)], both(np.hypot(X(p) - c[0], (Y(p) - c[1]) * .8 - .003) - .020, np.abs(Z(p) - c[2] - .012) - .004)), (-.13, neck - .15, -.24), (.13, neck + .02, .0), .0030, "C_UpperChest", .4)
    # the arm that burnt: wound in cloth from the elbow to the hand, and something in it still glows
    X_ = lambda p: X(p); along = lambda p: (X(p) + .32 * (Y(p) - arm) + .22 * Z(p)); gapy = lambda p: np.abs(((along(p)) / .042) % 1 - .5) * .042; B = ((.385, arm - .10, -.10), (.600, arm + .10, .10))
    P["bandage"] = Part(lambda p: smax(np.abs(s.skin(p) - .0085 - .0035 * ((along(p) / .042) % 1)) - .0050, both(.395 - X(p), X(p) - .590, .0050 - gapy(p) - 9. * (sin(X(p) * 47 + 1.2) < .1)), .002), *B, .0036, "body", .35); P["ember"] = Part(lambda p: both(np.abs(s.skin(p) - .0035) - .0040, .405 - X(p), X(p) - .580), *B, .0046, "body", .3)
    # the measuring rod on his back, with a jar of the well's water that still gives light
    a, b = V(.225, hip - .42, .250), V(-.165, neck + .36, .235); u = (b - a) / L(b - a); t = lambda p: (p - a) @ u; r_ = lambda p: L(p - a - t(p)[..., None] * u); l = float(L(b - a)); RB = (np.minimum(a, b) - .16, np.maximum(a, b) + .12); side = V(-.150, -.012, 0); tip = b - u * .05
    P["rod"] = Part(lambda p: low(cap(p, a, b, .0125, .0110) + .0010 * sin(t(p) * 70), rope(p, [tip, tip + V(-.045, .050, 0), tip + V(-.110, .045, 0), tip + side], (.0100, .0085, .0075, .0060))), *RB, .0042, "C_UpperChest", .3); P["notch"] = Part(lambda p: low(*[both(np.abs(r_(p) - .0125) - .0044, np.abs(t(p) - l * k) - .006) for k in (.03, .10, .17, .24, .31, .60, .67, .74, .81, .88)]), *RB, .0036, "C_UpperChest", .3)
    end = tip + side; body_, band, water, JB = jar(end - V(0, .150, 0), .052); P["jar"] = Part(body_, *JB, .0034, "C_UpperChest", .35); P["jar_band"] = Part(band, *JB, .0030, "C_UpperChest", .35); P["jar_light"] = Part(water, *JB, .0034, "C_UpperChest", .35); P["jar_cord"] = Part(lambda p: low(*[cap(p, end, end + V(x * .030, -.092, z * .030), .0032, .0032) for x, z in ((1, 0), (-.5, .87), (-.5, -.87))]), end - V(.07, .13, .07), end + V(.07, .03, .07), .0028, "C_UpperChest", .4)
    # hair of the sample; what is long is tied at the neck
    worn(P, FOLDER / HAIR["man"], h, only=lambda k, p: p[:, 1].max() < 1.80)
    P["tail_hair"] = Part(lambda p: low(*[strand(p, [h + V(x * .3, .055, .088), h + V(x * .6, .0, .135), h + V(x, -.10, .150), h + V(x * 1.3, -.21 - z, .150 + z * .3)], (.012, .020, .021, .0015), (.010, .016, .014, .0015), [(x * 3, .3, 1)] * 2) for x, z in ((-.022, .0), (.0, .05), (.022, .02), (.010, -.03))]), h + V(-.08, -.31, .03), h + V(.08, .10, .23), .0040, "C_Head", .3); P["tie"] = Part(lambda p: ell(p, h + V(0, .028, .118), (.022, .014, .020)), h + V(-.04, -.01, .07), h + V(.04, .06, .16), .0032, "C_Head", .4)
    head = h; F = Body(FOLDER / "Sakurada_Fumiriya.vrm", ("HAIR", "Eye", "FaceMouth", "FaceBrow", "CLOTH", "AccessoryNeck")); F = F.only((np.abs(F.p[:, 0] - head[0]) < .087) & (F.p[:, 2] < head[2] + .03) & (F.p[:, 1] > head[1] - .06)); face = F.skin(head + V(-.12, -.10, -.17), head + V(.12, .20, .06), fill=.02, h=.0035, soft=1.2); fy = head[1]
    P["beard"] = Part(lambda p: both(np.abs(face(p) - .0045 - .0026 * np.abs(sin(X(p) * 330 + Y(p) * 60))) - .0052, Y(p) - fy + .020 - .55 * clip(np.abs(X(p)) - .026, 0, .05), np.abs(X(p)) - .052, fy - .075 - Y(p), .017 - np.hypot(X(p), (Y(p) - fy + .012) * 1.5), Z(p) - head[2] + .02), head + V(-.11, -.10, -.17), head + V(.11, .06, .04), .0030, "C_Head", .4)
    face_paint(P, h, [l for x in (-1, 1) for l in ([(x * .024, .014), (x * .031, .003), (x * .034, -.008)], [(x * .022, .0315), (x * .034, .0275), (x * .048, .0270)], [(x * .009, .083), (x * .008, .072)])], w=.0010)      # his years
    return P

# ---- the water carrier ---------------------------------------------------------------------------------
def carrier(s):
    P = {}; hip, neck, h, arm = sizes(s); w = hip + .060
    shirt(P, s, w, .009); Coat(P, s, lambda p: 0 * Y(p) - 1., w - .010, .300, out=.013, flare=.030); robe(P, s, w, .40, .55, .92, 7, 1.0, under=.13); del P["tail_star"]; painted(P, "gown", "glaze", waves(.215, .010, 16), .0034); boots(P, s, lambda p: .30 + 0 * Y(p)); slacks(P, s, .28, .008, .003)
    wrapped(P, s, w, 2, "rope", .0105, .028); mantle(P, s, .300, .034, 1, .034); painted(P, "mantle", "glaze2", lambda p: np.abs(L(at(p, 0, neck + .02, .01)) - .235) - .0085, .0034)
    # a scarf round the neck against the dust
    n = neck + .012; P["scarf"] = Part(lambda p: low(*[np.hypot(np.hypot(X(p) / 1.05, Z(p) - .012) - q, (Y(p) - n - y - .18 * (Z(p) - .006)) * .80) - t - .0030 * sin(around(p) * 5 + Y(p) * 70) for q, y, t in ((.072, .020, .021), (.088, -.010, .022))]), (-.15, neck - .08, -.14), (.15, neck + .09, .15), .0050, "C_UpperChest", .25)
    # the jar on her back, in a net of rope
    c = V(0, hip + .235, .275); body_, band, water, B = jar(c, .135, 1.15); P["jar"] = Part(body_, *B, .0060, "C_UpperChest", .25); P["jar_band"] = Part(band, *B, .0050, "C_UpperChest", .3); P["jar_light"] = Part(water, *B, .0060, "C_UpperChest", .3)
    q = lambda p: at(p, *c); th = lambda p: np.arctan2(X(q(p)), Z(q(p))); P["net"] = Part(lambda p: both(np.abs(body_(p)) - .0062, low(*[np.abs(sin(th(p) * 5 + k * Y(q(p)) * 13)) * .024 - .0052 for k in (-1, 1)]), Y(q(p)) - .085, -.115 - Y(q(p))), *B, .0050, "C_UpperChest", .3)
    P["strap"] = Part(lambda p: both(np.abs(s.skin(p) - .050) - .0060, np.abs(np.abs(X(p)) - .092 + .10 * clip(neck - .10 - Y(p), 0, .2)) - .012, w + .02 - Y(p), Y(p) - neck - .06), (-.15, hip + .03, -.27), (.15, neck + .09, .22), .0050, "body", .3)
    worn(P, FOLDER / HAIR["woman"], h, skip=("_02",), only=lambda k, v: v[:, 1].max() < 1.6503); return P

# ---- the potter ----------------------------------------------------------------------------------------
def potter(s):
    P = {}; hip, neck, h, arm = sizes(s); w = hip + .025
    shirt(P, s, w - .02, .012); Coat(P, s, lambda p: .050 + .07 * clip((Y(p) - w) / (neck - w), 0, 1), w - .06, .330, out=.017, flare=.034); slacks(P, s, .26, .022, .016); boots(P, s, lambda p: .27 + 0 * Y(p)); wrapped(P, s, w, 2, "rope", .0105, .032)
    # the apron, with the marks of his fingers
    prof = flare(w, .98, .95); lay = lambda p: .010 + np.interp(Y(p), [a[0] for a in prof][::-1], [a[2] for a in prof][::-1]) * np.sqrt(np.maximum(1 - (X(p) / .21) ** 2, .1)); f = lambda p: smax(np.abs(-Z(p) - lay(p)) * .85 - .0060, both(np.abs(X(p)) - .115 - .03 * clip(w - Y(p), 0, .4), hip - .36 + .5 * np.abs(X(p)) ** 1.6 - Y(p), Y(p) - w + .004), .004)
    P["apron"] = Part(f, (-.19, hip - .42, -.32), (.19, w + .03, -.04), .0052, "skirt", .25, hang=w - .12); painted(P, "apron", "finger", lambda p: low(*[np.hypot((X(p) - x) * 1.5, Y(p) - hip + y) - .021 for x, y in ((-.07, .12), (-.045, .105), (-.02, .11), (.05, .20), (.072, .185), (.02, .27))]), .0030)
    mantle(P, s, .215, .036, 0, name="mantle", gap=.040); painted(P, "mantle", "glaze2", lambda p: np.abs(L(at(p, 0, neck + .02, .01)) - .165) - .0080, .0034)
    n = neck + .012; P["scarf"] = Part(lambda p: low(*[np.hypot(np.hypot(X(p) / 1.05, Z(p) - .012) - q, (Y(p) - n - y - .18 * (Z(p) - .006)) * .80) - t for q, y, t in ((.078, .016, .020), (.092, -.012, .020))]), (-.15, neck - .08, -.14), (.15, neck + .09, .15), .0050, "C_UpperChest", .25)
    # small jars at the belt
    for i, x in enumerate((.135, .175)):
        c = surf(s, x, w - .03, .045) + V(.01, -.075, .02 * i); b_, k_, _, B = jar(c, .030 - .004 * i); P[f"pot{i}"] = Part(b_, *B, .0028, "C_Hips", .4); P[f"pot{i}_band"] = Part(k_, *B, .0026, "C_Hips", .4)
    return P

CAST = {      # name: sample, skin picture from, shapes, what to keep of the body, iris colours
    "home_father": ("Sakurada_Fumiriya", "HairSample_Male", father, keep(.385, 1.36, bald), ((10, 84, 44), (120, 226, 150))),
    "home_carrier": ("Sendagaya_Shino", "Sendagaya_Shino", carrier, keep(.285, 1.24, bald), ((70, 34, 22), (230, 160, 110))),
    "home_potter": ("Sakurada_Fumiriya", "HairSample_Male", potter, keep(.300, 1.36), ((40, 70, 30), (180, 220, 120)))}
if __name__ == "__main__": T.CAST.update({n: (*c, off) for n, c in CAST.items()}); T.main(FOLDER, sys.argv[2:] or list(CAST))

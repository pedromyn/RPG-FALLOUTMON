"""Sculpts the owner's two ideas into godot/showcase/<name>.glb with a face sheet each: Smilastic, a round ball with a smile and an elastic arm,
and Cubanana, a cube in a tuxedo that keeps a straight face and throws bananas.
Usage: python tools/sculpt/smile_and_cube.py [name ...]      (needs numpy, scipy, pillow and fast-simplification)
"""
import sys
from myths import dots
from seaside import *

def bone_of(*l): return [(n, i, tuple(map(float, c))) for n, i, c in l]
BASE = lambda hip, neck, sh, leg: [("root", None, (0, 0, 0)), ("body", 0, (0, hip, 0)), ("head", 1, (0, neck, 0)), ("arm_l", 1, sh), ("arm_r", 1, (-sh[0], *sh[1:])), ("leg_l", 0, leg), ("leg_r", 0, (-leg[0], *leg[1:]))]

def drawn(name, x, y, paint_):
    """Draws the three frames of a face (open, blinking, happy) by hand. paint_(kind, line, oval, pie) gets brushes that work in the head's own units."""
    W, k = 1024, 2; H = int(W * (y[1] - y[0]) / (x[1] - x[0])) // 4 * 4; out = Image.new("RGBA", (W, H * 3)); u = W * k / (x[1] - x[0]); P_ = lambda a, b: ((a - x[0]) * u, (y[1] - b) * u)
    for i, kind in enumerate(("open", "blink", "happy")):
        im = Image.new("RGBA", (W * k, H * k), (50, 34, 40, 0)); d = ImageDraw.Draw(im)
        def oval_(cx, cy, rx, ry, c): d.ellipse([*P_(cx - rx, cy + ry), *P_(cx + rx, cy - ry)], fill=c)
        def line(pts, c, w):
            q = [P_(*a) for a in pts]; d.line(q, fill=c, width=int(w * u), joint="curve"); r = w * u / 2
            for a, b in q: d.ellipse([a - r, b - r, a + r, b + r], fill=c)
        def pie(cx, cy, rx, ry, c): d.pieslice([*P_(cx - rx, cy + ry), *P_(cx + rx, cy - ry)], 0, 180, fill=c)
        paint_(kind, line, oval_, pie); out.paste(im.resize((W, H), Image.LANCZOS), (0, H * i))
    out.save(OUT / f"{name}_face.png")
BLANK = dict(eye=(9., 9., .01, .01), iris=((0, 0, 0), (0, 0, 0)), ink=(50, 34, 40), mouth=(9., "none"))

def smilastic():
    C = V(0, .415, 0); ball = lambda p: L(p - C) - .400
    SR, SL = [(-.34, .42, .06), (-.49, .36, .16), (-.60, .40, .30)], [(.34, .42, .04), (.49, .42, .06), (.60, .56, .08)]
    FR, FL = V(-.625, .430, .370), V(.620, .665, .09)
    fists = lambda p: np.minimum(smin(L(p - FR) - .118, cap(p, tuple(FR + V(.07, .05, -.01)), tuple(FR + V(.095, .125, .02)), .042, .036), .03), smin(L(p - FL) - .098, dots([(tuple(FL + V(-.075, .075, .01)), .042), (tuple(FL + V(-.005, .105, .01)), .044), (tuple(FL + V(.070, .080, .01)), .042), (tuple(FL + V(-.105, -.005, .03)), .038)])(p), .03))
    arms = lambda p: np.minimum(chain(p, SR, [.070, .062, .060], .03), chain(p, SL, [.070, .062, .058], .03))
    goo = lambda p: smin(ball(p), smin(arms(p), fists(p), .05), .035)
    B = BASE(.415, .60, (.34, .42, .04), (.15, .08, .0)) + bone_of(("fist", 4, tuple(FR)))
    def w(v):                                      # the arm belongs to the fist more and more towards its end, so it stretches like rubber; the ball stays round
        d = FR - V(*SR[0]); s = (v - V(*SR[0])) @ d / float(d @ d); near = np.maximum(1 - ss(.075, .105, chain(v, [*SR, tuple(FR)], [.001] * 4, .001)), 1 - ss(.19, .24, np.linalg.norm(v - FR, axis=1)))
        f = (v[:, 0] < -.30) * near * np.clip((s - .30) / .50, 0, 1); l = ss(.40, .47, v[:, 0]); return {"fist": f, "arm_l": l, "body": 1 - f - l}
    X, Y = (-.290, .290), (.150, .660)
    make("smilastic", B, {"goo": (goo, (-.78, -.01, -.44), (.76, .86, .52), .0105, w)}, (ball, X, Y, {**BLANK, "depth": (.05, .60)}, "body", .005))
    ink = (58, 34, 30, 255)
    def face(kind, line, oval_, pie):
        for m in (-1, 1):
            if kind == "open": oval_(m * .100, .520, .034, .066, ink); oval_(m * .100 - .009, .549, .011, .018, (255, 255, 255, 255))
            elif kind == "blink": line([(m * .100 - .036, .508), (m * .100 + .036, .508)], ink, .015)
            else: line([(m * .100 + .040 * np.cos(a), .497 + .046 * np.sin(a)) for a in np.linspace(0, np.pi, 14)], ink, .017)
            oval_(m * .222, .405, .036, .022, (255, 150, 80, 255))
        if kind == "happy": pie(0, .400, .165, .160, ink); pie(0, .383, .140, .124, (226, 70, 70, 255)); oval_(0, .292, .072, .030, (255, 150, 130, 255))
        else:
            line([(.180 * np.cos(a), .405 + .170 * np.sin(a)) for a in np.linspace(np.pi * 1.06, np.pi * 1.94, 30)], ink, .019)
            for m in (-1, 1): line([(m * .194, .392), (m * .162, .362)], ink, .017)
    drawn("smilastic", X, Y, face)

def cubanana():
    cube = lambda p: block(p, (0, .500, 0), (.330, .330, .330), .075)
    SR, SL = [(-.315, .345, .05), (-.440, .335, .10), (-.468, .490, .175)], [(.315, .345, .03), (.425, .300, .05), (.448, .235, .085)]; HR, HL = V(-.478, .585, .225), V(.452, .160, .110)
    hands = lambda p: np.minimum(smin(L(p - HR) - .070, cap(p, SR[2], tuple(HR), .046, .046), .02), smin(L(p - HL) - .066, cap(p, SL[2], tuple(HL), .046, .046), .02))
    # the tuxedo is a second skin over the lower half of the cube, cut open in front
    ax = lambda p: np.abs(p[..., 0]); t = lambda p: (p[..., 1] - .235) / .195; vee = lambda p: ax(p) - .120 * t(p); front = lambda p: .20 - p[..., 2]
    top, low = .430, .185; opening = lambda p: np.maximum(np.maximum(vee(p), front(p)), .235 - p[..., 1]); gap = lambda p: np.maximum(np.maximum(ax(p) - .55 * (.222 - p[..., 1]), front(p)), p[..., 1] - .222)
    jacket = lambda p: smax(smax(cube(p) - .024, np.maximum(p[..., 1] - top, low - p[..., 1]), .012), -np.minimum(opening(p), gap(p)), .006)
    shirt = lambda p: np.maximum(np.maximum(cube(p) - .012 - .0025 * (np.abs(np.sin(p[..., 0] * 130)) > .5) * (ax(p) > .022), p[..., 1] - top - .004), np.maximum(ax(p) - .135, np.maximum(front(p), .22 - p[..., 1])))
    pants = lambda p: np.minimum(smax(cube(p) - .012, p[..., 1] - .260, .008), cap(sx(p), (.150, .20, .0), (.150, .080, .0), .074, .078)); shoes = lambda p: smax(ell(sx(p), (.155, .040, .040), (.090, .058, .128)), .002 - p[..., 1], .01)
    def lapel(p):                                  # a wide pointed part, and above the notch the collar
        v, y = vee(p), p[..., 1]; wide = smax(smax(-v, v - .018 - .080 * np.clip(t(p) / .7, 0, 1), .004), smax(y - .372 - .45 * (v - .03), .238 - y, .004), .006)
        collar = smax(smax(-v, v - .050, .004), np.abs(y - .408) - .022, .006); return smax(np.maximum(cube(p) - .040, front(p)), np.minimum(wide, collar), .009)
    bow = lambda p: np.minimum(smax(np.maximum(np.abs(p[..., 1] - .418) - .016 - .34 * ax(p), ax(p) - .098), np.abs(p[..., 2] - .366) - .022, .014), block(p, (0, .418, .372), (.020, .022, .026), .010))
    sleeves = lambda p: np.minimum(chain(p, SR, [.074, .068, .066], .02), chain(p, SL, [.074, .068, .066], .02))
    def cuff(p, a, b): a, b = V(*a), V(*b); n = (b - a) / np.linalg.norm(b - a); s = (p - a) @ n; return smax(np.linalg.norm(p - a - s[..., None] * n, axis=-1) - .064, np.abs(s - .058) - .024, .008)
    cuffs = lambda p: np.minimum(cuff(p, SR[2], HR), cuff(p, SL[2], HL)); studs = dots([((0, .345, .345), .011), ((0, .290, .345), .011), ((0, .228, .357), .017)])
    hanky = lambda p: np.maximum(np.minimum.reduce([np.abs(p[..., 0] - .243 - d) + .75 * np.abs(p[..., 1] - .338) - h for d, h in ((-.020, .028), (.004, .036), (.026, .026))]), np.abs(p[..., 2] - .354) - .010 + 9 * (p[..., 1] < .330)); welt = lambda p: block(p, (.245, .328, .354), (.050, .008, .008), .004)
    # a banana: a bent line, five-sided, with dark ends
    C = HR + V(-.02, .05, .085); K = [tuple(map(float, C + V(-.05 + .175 * (1 - np.cos(a)) * 1.25 - .0, .245 * np.sin(a), .03 * np.cos(a)))) for a in np.linspace(-1.15, 1.10, 9)]
    def curve(p, R):
        q = smooth(K, 3); return chain(p, q, np.interp(np.linspace(0, 1, len(q)), [0, .10, .30, .55, .80, .93, 1], R).tolist(), .004)
    ridge = lambda p: -.0035 * np.cos(5 * np.arctan2(p[..., 2] - C[2], p[..., 0] - C[0] - .02 - 2.8 * (p[..., 1] - C[1]) ** 2)); banana = lambda p: curve(p, [.022, .040, .060, .064, .054, .028, .018]) + ridge(p)
    ends = lambda p: np.minimum(cap(p, K[-1], tuple(map(float, V(*K[-1]) + V(.035, .055, 0))), .020, .024), L(p - V(*K[0])) - .026); spots = lambda p: np.maximum(np.abs(banana(p)) - .004, np.minimum.reduce([L((p - C - V(x, y, z)) * V(1, .55, .6)) - s for x, y, z, s in ((-.075, .06, .06, .016), (-.02, -.10, .10, .013), (-.10, -.04, .05, .010), (-.01, .13, .08, .011), (-.10, .0, -.05, .015), (-.06, -.09, -.01, .010), (-.05, .0, .10, .009))]))
    B = BASE(.22, .30, (.315, .345, .03), (.150, .20, 0)) + bone_of(("banana", 4, tuple(C)))
    X, Y = (-.225, .225), (.440, .700); BB = (tuple(C - V(.20, .32, .13)), tuple(C + V(.30, .36, .16)))
    P = {"cube": (cube, (-.35, .15, -.35), (.35, .85, .35), .0110, "body"), "arm": (hands, (-.57, .08, -.02), (.54, .68, .32), .0070, "arm_"), "jacket": (jacket, (-.37, .17, -.37), (.37, .45, .37), .0080, "body"), "shirt": (shirt, (-.15, .21, .19), (.15, .45, .36), .0050, "body"), "pants": (pants, (-.36, .06, -.36), (.36, .27, .36), .0085, lambda v: (lambda h, l: {"body": h, "leg_l": (1 - h) * l, "leg_r": (1 - h) * (1 - l)})(ss(.13, .18, v[:, 1]), 1. * (v[:, 0] > 0))),
         "shoe": (shoes, (-.26, -.005, -.10), (.26, .11, .18), .0065, "leg_"), "lapel": (lapel, (-.26, .22, .19), (.26, .45, .38), .0028, "body"), "bow": (bow, (-.11, .35, .33), (.11, .48, .41), .0030, "body"), "sleeve": (sleeves, (-.56, .15, -.06), (.54, .57, .27), .0070, "arm_"), "cuff": (cuffs, (-.57, .10, .0), (.54, .62, .30), .0055, "arm_"),
         "stud": (studs, (-.03, .20, .32), (.03, .37, .38), .0035, "body"), "hanky": (hanky, (.18, .32, .33), (.31, .39, .38), .0030, "body"), "welt": (welt, (.18, .31, .33), (.31, .35, .38), .0035, "body"), "banana": (banana, *BB, .0060, "banana"), "stem": (ends, *BB, .0050, "banana"), "spot": (spots, *BB, .0045, "banana")}
    make("cubanana", B, P, (cube, X, Y, {**BLANK, "depth": (.10, .50)}, "body", .004), .5)
    def face(kind, line, oval_, pie):              # it never changes, except for a blush when it is happy
        ink = (52, 48, 66, 255); w = .012 if kind == "blink" else .020
        for m in (-1, 1): line([(m * .120 - .034, .615), (m * .120 + .034, .615)], ink, w)
        line([(-.032, .530), (.032, .530)], ink, .016)
        if kind == "happy":
            for m in (-1, 1): oval_(m * .165, .555, .034, .018, (255, 160, 170, 255))
    drawn("cubanana", X, Y, face)

ALL_ = dict(smilastic=smilastic, cubanana=cubanana)

if __name__ == "__main__":
    for n in sys.argv[1:] or ALL_: ALL_[n]()

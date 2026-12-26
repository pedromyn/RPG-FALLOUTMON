"""Sculpts Bottlenewt into godot/showcase/bottlenewt.glb with its face sheet: a sail-backed dinosaur whose sail is a row of corked bottles.
Usage: python tools/sculpt/bottlenewt.py
"""
from seaside import *

def bottlenewt():
    head = lambda p: smin(ell(p, (0, 1.03, .17), (.235, .195, .225)), ell(p, (0, .935, .39), (.165, .108, .215)), .07)
    neck = lambda p: cap(p, (0, .60, .02), (0, .95, .12), .205, .150)
    torso = lambda p: smin(ell(p, (0, .50, -.02), (.225, .240, .290)), neck(p), .08)
    T = [(0, .46, -.20), (0, .36, -.48), (0, .25, -.76), (0, .24, -1.02), (0, .34, -1.24)]
    tail = lambda p: rope(p, T, [.185, .140, .090, .055, .022], .05, 5)
    thigh = lambda p: smin(ell(tilt(sx(p), (.195, .40, -.05), .25), (0, 0, 0), (.100, .190, .150)), cap(sx(p), (.205, .28, -.10), (.205, .085, -.055), .070, .055), .05)
    foot = lambda p: smin(ell(sx(p), (.205, .048, .035), (.088, .050, .130)), smin(cap(sx(p), (.150, .040, .10), (.135, .034, .165), .038, .030), smin(cap(sx(p), (.205, .040, .12), (.205, .034, .185), .038, .030), cap(sx(p), (.260, .040, .10), (.277, .034, .160), .038, .030), .015), .015), .03)
    legs = lambda p: smin(thigh(p), foot(p), .04)
    arms = lambda p: smin(chain(sx(p), [(.180, .665, .14), (.262, .560, .200), (.225, .500, .315)], [.055, .044, .038], .03), ell(sx(p), (.222, .492, .335), (.046, .036, .046)), .02)
    # the row of bottles: where each stands, how far it leans back, how tall and how wide
    R = [((0, .900, -.030), .16, .47, .078), ((0, .770, -.165), .36, .60, .098), ((0, .655, -.330), .57, .62, .104), ((0, .535, -.505), .78, .48, .088), ((0, .420, -.680), .95, .33, .066)]
    at = lambda p, i: tilt(p, R[i][0], -R[i][1])
    def flask(p, i, s=0.):                          # s: how far inside the glass
        q = at(p, i); h, r = R[i][2], R[i][3] - s; return smin(smin(disc(q, -.02, h * .60, r, r * .45), ell(q, (0, h * .60, 0), (r, r * .75, r)), .02), disc(q, h * .6, h * .98 - s, R[i][3] * .42 - s * .6, .006), .035)
    each = lambda f: (lambda p: np.minimum.reduce([f(p, i) for i in range(5)]))
    glass = each(lambda p, i: np.minimum(flask(p, i), ring(at(p, i), R[i][2] * .955, R[i][3] * .42, .011)))
    def water(odd): return lambda p: np.minimum.reduce([smax(flask(p, i, .013), at(p, i)[..., 1] - R[i][2] * (.60, .52, .62, .50, .58)[i] - .006 * np.sin(p[..., 2] * 60), .006) for i in range(odd, 5, 2)])
    cork = each(lambda p, i: disc(at(p, i), R[i][2] * .93, R[i][2] * 1.13, R[i][3] * .40, .010))
    def fish(p): q = at(p, 2) - V(.045, .165, .010); return smin(ell(q, (0, 0, 0), (.022, .036, .050)), smax(ell(q, (0, 0, -.062), (.010, .042, .032)), -(np.hypot(q[..., 1], q[..., 2] + .105) - .022), .006), .014)
    def scroll(p):                                  # a message somebody sent
        q = at(p, 1) - V(0, .150, 0); y, x = turn(q[..., 1], q[..., 0], .35); return np.maximum(np.hypot(x, q[..., 2]) - .034 - .004 * np.sin(np.arctan2(x, q[..., 2]) * 1 + 1), np.abs(y) - .100)
    def tie(p): q = at(p, 1) - V(0, .150, 0); y, x = turn(q[..., 1], q[..., 0], .35); return np.maximum(np.hypot(x, q[..., 2]) - .040, np.abs(y) - .011)
    def star(p): q = at(p, 3) - V(.050, .090, 0); a = np.arctan2(q[..., 2], q[..., 1]); r = np.hypot(q[..., 2], q[..., 1]); return np.maximum(r - .032 - .016 * np.cos(a * 5), np.abs(q[..., 0]) - .016 + r * .18)
    def web(p):                                     # skin stretched between the bottles, like the sail it used to be
        d = FAR(p)
        for i in range(4):
            a, b = at(p, i), at(p, i + 1); t = np.clip(-a[..., 2] / np.maximum(-a[..., 2] + b[..., 2], 1e-3), 0, 1); h = R[i][2] * .74 * (1 - t) + R[i + 1][2] * .74 * t - .10 * np.sin(np.pi * t); y = a[..., 1] * (1 - t) + b[..., 1] * t
            d = np.minimum(d, np.maximum(np.maximum(np.abs(p[..., 0]) - .013 - .004 * np.sin(t * 25), np.maximum(y - h, -.08 - y)), np.maximum(a[..., 2], -b[..., 2])) * .8)
        return d
    def spikes(p):                                  # small ones in front of the sail, behind it and on the tail
        d = FAR(p)
        for a, b, r in (((0, 1.13, .02), (0, 1.27, -.10), .050), ((0, 1.185, .13), (0, 1.29, .05), .040), ((0, .36, -.80), (0, .47, -.90), .040), ((0, .31, -.93), (0, .41, -1.02), .032)): d = np.minimum(d, cap(p * V(1.5, 1, 1), a, b, r, .006))
        return d
    def fin(p): z, y = p[..., 2] + 1.24, p[..., 1] - .36; a, b = turn(-z, y, .55); u = np.clip((a + .16) / .36, 0, 1); return smax((np.abs(b) - .145 * np.sin(np.pi * u ** .8 * .92) - .014 * np.abs(np.sin(a * 60))) * .7, np.maximum(np.abs(p[..., 0]) - .014, np.maximum(-.16 - a, a - .20 + .10 * (1 - np.clip(np.abs(b) / .12, 0, 1)))), .01)
    def frill(p):                                   # three swept gills on each side of the head: the newt that is still in there
        q = sx(p); d = FAR(p)
        for a, b, c in (((.185, 1.13, .10), (.300, 1.255, .00), (.395, 1.315, -.11)), ((.215, 1.045, .08), (.355, 1.095, -.02), (.465, 1.100, -.13)), ((.200, .955, .07), (.325, .935, -.02), (.420, .890, -.11))):
            d = np.minimum(d, rope(q, [a, b, c], [.036, .028, .010], .01, 4)); A = smooth([a, b, c], 4); ax = V(*c) - V(*a); ax /= np.linalg.norm(ax); nrm = np.cross(ax, V(.55, 0, 1)); nrm /= np.linalg.norm(nrm)
            for i, o in enumerate(np.array(A)[1:]):
                for s in (-1, 1): d = smin(d, cap(q, o, o + (nrm * s + ax * .55).astype(np.float32) * (.030 + .075 * np.sin(np.pi * (i + 1.5) / (len(A) + 1))), .013, .007), .008)
        return d
    lip = lambda p: .902 + .030 * np.clip((.40 - p[..., 2]) / .2, -.3, 1) + .010 * np.cos(p[..., 0] * 28)
    def body(p):
        d = smin(smin(head(p), torso(p), .07), tail(p), .08); d = smin(d, legs(p), .045); d = smin(d, arms(p), .03)
        for m in (-1, 1): d = smin(d, ell(p, (m * .125, 1.165, .235), (.080, .040, .095)), .04); d = smin(d, ell(p, (m * .062, 1.005, .535), (.038, .028, .036)), .025)
        for c, a, h, r in R: d = smin(d, smax(np.abs(np.hypot(tilt(p, c, -a)[..., 0], tilt(p, c, -a)[..., 2]) - r - .010) - .014, np.abs(tilt(p, c, -a)[..., 1] - .012) - .055, .012), .035)      # it has grown round them
        return smax(d, -np.maximum(np.abs(p[..., 1] - lip(p)) - .0065, np.maximum(.24 - p[..., 2], -(head(p) + .020))), .005)
    belly = lambda p: smax(paint(body, lambda p: np.abs(p[..., 0]) - .125 - .02 * np.cos(p[..., 1] * 9) + .10 * np.clip(.40 - p[..., 1], 0, 1), .0062)(p), np.maximum(np.maximum(.05 - p[..., 2], .22 - p[..., 1]), np.minimum(p[..., 1] - .86, np.maximum(p[..., 1] - lip(p) + .004, .28 - p[..., 2]))), .004)
    bars = lambda p: np.maximum(belly(p) - .003, np.minimum.reduce([np.abs(p[..., 1] - y - .3 * p[..., 0] ** 2) for y in (.34, .44, .54, .64, .74)]) - .0055)
    saddle = lambda p: np.maximum(np.abs(body(p)) - .0060, (np.abs(((p[..., 2] * 5.2 + .25) % 1) - .5) - .13 - .30 * np.clip(p[..., 1] - (.52 + .30 * np.clip(p[..., 2] + .35, -1, .3)), -.6, .10)) * .16 + 9 * (p[..., 2] > -.02))
    spots = lambda p: np.maximum(np.abs(body(p)) - .0058, np.minimum.reduce([L(sx(p) - V(*c)) - r for c, r in (((.27, .47, .03), .042), ((.285, .39, -.05), .030), ((.26, .50, -.09), .026), ((.215, 1.02, .24), .020), ((.19, .97, .30), .015), ((.235, .97, .20), .014))]))
    def teeth(p):
        q = sx(p); d = FAR(p)
        for x, z0, l in ((.040, .59, .030), (.090, .565, .062), (.128, .50, .036), (.146, .43, .044), (.152, .36, .030)):
            lo, hi = .15, .75
            for _ in range(20): k = (lo + hi) / 2; lo, hi = (k, hi) if head(V(x, .905, k)[None])[0] < 0 else (lo, k)
            y = float(lip(V(x, .9, lo)[None])[0]); d = np.minimum(d, cap(q, (x, y + .010, lo - .010), (x * .98, y - l, lo - .002), .0165, .003))
        return d
    nostril = lambda p: ell(sx(p), (.066, 1.008, .568), (.012, .015, .012))
    def claws(p):
        q = sx(p); d = FAR(p)
        for a, b in (((.132, .040, .185), (.126, .012, .235)), ((.205, .040, .205), (.205, .012, .258)), ((.280, .040, .180), (.290, .012, .228)), ((.200, .478, .365), (.190, .440, .395)), ((.228, .474, .372), (.226, .432, .402)), ((.254, .480, .360), (.264, .442, .388))): d = np.minimum(d, cap(q, a, b, .021, .004))
        return d
    B = [("root", None, (0, 0, 0)), ("body", 0, (0, .42, -.02)), ("head", 1, (0, .86, .08)), ("arm_l", 1, (.180, .665, .14)), ("arm_r", 1, (-.180, .665, .14)), ("leg_l", 0, (.195, .46, -.05)), ("leg_r", 0, (-.195, .46, -.05)), ("tail_1", 1, (0, .33, -.66)), ("tail_2", 7, (0, .24, -.96)), ("gill_l", 2, (.19, 1.05, .09)), ("gill_r", 2, (-.19, 1.05, .09))]
    def skin(v):
        rest = np.ones(len(v), np.float32); out = {}; c = smin(torso(v), smin(head(v), tail(v), .08), .07); side = ss(-.02, .02, v[:, 0])
        def limb(n, f, k, mask=1.): nonlocal rest; a = rest * np.clip(.5 + (c - f(v) - k * .3) / k, 0, 1) * mask; out[n + "l"] = a * side; out[n + "r"] = a * (1 - side); rest = rest - a
        limb("arm_", arms, .05, (v[:, 1] < .72) * 1.); limb("leg_", legs, .06, (v[:, 1] < .60) * 1.)
        h = ss(.80, .97, v[:, 1] + .35 * (v[:, 2] - .08)) * ss(-.08, .02, v[:, 2]); t2 = np.clip((-v[:, 2] - .88) / .16, 0, 1); t1 = np.clip((-v[:, 2] - .74) / .16, 0, 1) * (1 - t2)
        out["head"] = rest * h; out["tail_1"] = rest * t1 * (1 - h); out["tail_2"] = rest * t2 * (1 - h); out["body"] = rest * (1 - h) * (1 - t1 - t2); return out
    A = ((-.36, -.01, -1.30), (.36, 1.26, .64)); J = ((-.125, .36, -1.00), (.125, 1.52, .08)); G = ((-.52, .84, -.18), (.52, 1.40, .18))
    P = {"skin": (body, *A, .0095, skin), "belly": (belly, (-.20, .18, .0), (.20, .98, .64), .0072, skin), "bar": (bars, (-.20, .18, .0), (.20, .98, .64), .0058, skin), "stripe": (saddle, (-.36, .14, -1.28), (.36, .98, .0), .0080, skin), "spot": (spots, (-.34, .32, -.14), (.34, 1.08, .36), .0062, skin),
         "glass": (glass, *J, .0080, "body"), "water": (water(0), *J, .0085, "body"), "tonic": (water(1), *J, .0085, "body"), "cork": (cork, *J, .0068, "body"), "fish": (fish, (-.06, .70, -.62), (.12, .92, -.32), .0045, "body"), "scroll": (scroll, (-.09, .75, -.36), (.09, 1.04, -.12), .0050, "body"), "tie": (tie, (-.06, .82, -.32), (.06, .96, -.16), .0040, "body"), "star": (star, (.0, .54, -.64), (.09, .66, -.50), .0042, "body"),
         "web": (web, (-.03, .40, -1.00), (.03, 1.42, .04), .0068, "body"), "spike": (spikes, (-.05, .28, -1.06), (.05, 1.32, .16), .0060, skin), "fin": (fin, (-.03, .16, -1.52), (.03, .66, -1.04), .0068, "tail_2"), "gill": (frill, *G, .0068, "gill_"), "teeth": (teeth, (-.18, .81, .28), (.18, .95, .64), .0048, "head"), "nostril": (nostril, (-.09, .98, .53), (.09, 1.04, .60), .0045, "head"), "claw": (claws, (-.32, .0, .15), (.32, .52, .44), .0050, skin)}
    look = dict(eye=(.128, 1.085, .050, .062), iris=((16, 70, 110), (120, 245, 215)), ink=(18, 34, 58), pupil="slit", brow=((18, 60, 78), 1.158, .016, .017), mouth=(1.0, "none"), depth=(.12, .42))
    make("bottlenewt", B, P, (head, (-.200, .200), (1.005, 1.185), look, "head", .005))

if __name__ == "__main__": bottlenewt()

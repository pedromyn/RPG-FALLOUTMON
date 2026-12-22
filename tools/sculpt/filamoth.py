"""Sculpts Filamoth into godot/showcase/filamoth.glb with its face sheet: a moth whose wings are the last neon sign in town.
Usage: python tools/sculpt/filamoth.py
"""
from seaside import *

BOLT = dict(eye=(.118, .915, .062, .080), lash=2, cheek=(.196, .838, (255, 150, 130)), mouth=(.835, "small"), grin=.030)
def moth(name, extra, iris, ink, pupil=None, ruffled=True, **more):
    head = lambda p: ell(p, (0, .93, .02), (.265, .225, .225)); torso = lambda p: ell(p, (0, .58, 0), (.150, .15, .14)); arms = lambda p: cap(sx(p), (.13, .62, .10), (.175, .53, .18), .045, .034)
    def fur(p):
        d = smin(head(p), ell(p, (0, 1.12, .03), (.085, .075, .08)), .05)
        for m in (-1, 1): d = smin(d, cap(p, (m * .20, .86, .03), (m * .305, .81, .02), .055, .012), .04)
        return smin(d, cap(p, (0, 1.14, .05), (.055, 1.23, .08), .035, .008), .03)
    def ruff(p): q = p - V(0, .70, .02); a = np.arctan2(q[..., 0], q[..., 2]); r = np.hypot(q[..., 0], q[..., 2]); w = np.abs(((a * 11 / (2 * np.pi)) % 1) - .5) * 2; return smin(ell(p, (0, .70, .02), (.215, .095, .195)), np.hypot(r - .185 - .035 * w, (q[..., 1] + .045 + .035 * w) * .9) - .028 - .016 * w, .03)
    B = [("root", None, (0, 0, 0)), ("body", 0, (0, .55, 0)), ("head", 1, (0, .76, 0)), ("wing_l", 1, (.10, .70, -.10)), ("wing_r", 1, (-.10, .70, -.10)), ("hind_l", 1, (.10, .60, -.10)), ("hind_r", 1, (-.10, .60, -.10)), ("ant_l", 2, (.08, 1.11, .05)), ("ant_r", 2, (-.08, 1.11, .05)), ("tail", 1, (0, .50, 0)), ("arm_l", 1, (.13, .62, .10)), ("arm_r", 1, (-.13, .62, .10))]
    P = {"fur": (fur, (-.34, .68, -.24), (.34, 1.26, .27), .0088, "head"), "torso": (lambda p: smin(torso(p), arms(p), .03), (-.23, .41, -.16), (.23, .75, .24), .0085, lambda v: (lambda a, s: {"body": 1 - a, "arm_l": a * s, "arm_r": a * (1 - s)})(np.clip(.5 + (torso(v) - arms(v)) / .05, 0, 1), (v[:, 0] > 0) * 1.))}
    if ruffled: P["ruff"] = (ruff, (-.29, .56, -.26), (.29, .82, .30), .0078, "body")
    make(name, B, P | extra, (head, (-.24, .24), (.775, 1.03), BOLT | dict(iris=iris, ink=ink, pupil=pupil) | more, "head", .004))
def pane(p, c, r, a, back=.22):                    # a wing as a flat oval: how far outside its edge, and how far in front of its plane
    q = sx(p); x, y = turn(q[..., 0] - c[0], q[..., 1] - c[1], a); k0 = np.hypot(x / r[0], y / r[1]); k1 = np.hypot(x / r[0] ** 2, y / r[1] ** 2); return k0 * (k0 - 1) / np.maximum(k1, 1e-6), q[..., 2] + .12 + back * (q[..., 0] - .1), x, y
UP, LOW = ((.500, .960), (.420, .250), .55), ((.370, .480), (.280, .190), -.55)

def filamoth():
    tube = lambda e, w, r=.015: np.hypot(e, np.abs(w + .030) - .030) - r          # bent on both faces of the board
    def cyan(p): a, b = pane(p, *UP), pane(p, *LOW); return np.minimum(tube(a[0], a[1]), tube(b[0], b[1]))
    def pink(p):
        a, b = pane(p, *UP), pane(p, *LOW); star = lambda x, y, r: (lambda t, q: np.hypot(x, y) - r * (.62 + .38 * np.cos(t * 5)))(np.arctan2(x, y), 0)
        return np.minimum.reduce([tube(a[0] + .062, a[1], .012), tube(star(a[2] - .10, a[3], .115) * .7, a[1], .012), tube(b[0] + .055, b[1], .012)])
    def gold(p): a, b = pane(p, *UP), pane(p, *LOW); veins = np.minimum.reduce([np.maximum(np.abs(a[3] - s * (a[2] + .36) * .28), np.maximum(a[2] + .02, -.31 - a[2])) for s in (-1, 0, 1)]); return np.minimum(np.hypot(np.maximum(veins, 0), np.abs(a[1] + .030) - .030) - .011, np.minimum(tube(np.hypot(b[2] - .06, b[3]) - .055, b[1], .012), tube(np.hypot(b[2] + .10, b[3]) - .030, b[1], .011)))
    def board(p): a, b = pane(p, *UP), pane(p, *LOW); return np.minimum(np.maximum(a[0] - .004, np.abs(a[1] + .030) - .008), np.maximum(b[0] - .004, np.abs(b[1] + .030) - .008))
    def clips(p):
        d = FAR(p)
        for w, n in ((UP, 7), (LOW, 5)):
            e, z, x, y = pane(p, *w); a = np.arctan2(y / w[1][1], x / w[1][0]); t = np.abs(((a / (2 * np.pi) * n) % 1) - .5) * (2 * np.pi / n) * w[1][1]; d = np.minimum(d, np.maximum(np.maximum(t - .020, np.abs(e) - .024), np.abs(z + .008) - .020))
        return d
    ants = lambda p: rope(sx(p), [(.08, 1.11, .05), (.15, 1.27, .07), (.27, 1.35, .09), (.33, 1.28, .10), (.27, 1.23, .10)], [.014] * 5, .004, 6); caps_ = lambda p: np.minimum(cap(sx(p), (.075, 1.09, .05), (.095, 1.15, .053), .024), L(sx(p) - V(.265, 1.225, .10)) - .020)
    box = lambda p: smax(block(p, (0, .60, -.175), (.110, .120, .060), .018), -np.maximum(np.abs(p[..., 1] - .60) - .004, -.2 - p[..., 2] + 9 * (p[..., 2] > -.22)), .003)
    abd = lambda p: smin(ell(p, (0, .40, .0), (.135, .175, .130)), ell(p, (0, .24, .01), (.085, .10, .085)), .05); rings = lambda p: np.minimum.reduce([np.abs(p[..., 1] - y) for y in (.46, .37, .28)]) ; bands = lambda p: np.hypot(abd(p) - .006, rings(p)) - .014
    cord = lambda p: rope(p, [(0, .17, .0), (.02, .06, -.05), (.09, .0, -.12), (.06, -.08, -.20), (-.05, -.10, -.22)], [.018] * 5, .004, 6); plug = lambda p: np.minimum(cap(p, (-.05, -.10, -.22), (-.13, -.10, -.225), .036, .030), np.minimum(cap(p, (-.15, -.085, -.225), (-.205, -.085, -.225), .009), cap(p, (-.15, -.118, -.225), (-.205, -.118, -.225), .009)))
    W = ((-.98, .24, -.42), (.98, 1.42, -.04)); by = lambda v: (lambda s, h: {"wing_l": s * h, "wing_r": (1 - s) * h, "hind_l": s * (1 - h), "hind_r": (1 - s) * (1 - h)})((v[:, 0] > 0) * 1., (v[:, 1] > .66 + .0 * v[:, 0]) * 1.)
    moth("filamoth", {"tube_a": (cyan, *W, .0062, by), "tube_b": (pink, *W, .0055, by), "tube_c": (gold, *W, .0055, by), "board": (board, *W, .0075, by), "clip": (clips, *W, .0070, by), "tube_d": (ants, (-.37, 1.08, .0), (.37, 1.39, .14), .0055, "ant_"), "cap": (caps_, (-.31, 1.05, .02), (.31, 1.26, .14), .0055, "ant_"), "box": (box, (-.13, .46, -.25), (.13, .74, -.10), .0065, "body"), "belly": (abd, (-.16, .12, -.16), (.16, .60, .16), .0082, "tail"), "tube_e": (bands, (-.17, .22, -.17), (.17, .50, .17), .0055, "tail"), "cord": (cord, (-.10, -.14, -.26), (.13, .20, .05), .0060, "tail"), "plug": (plug, (-.23, -.16, -.27), (.0, -.04, -.17), .0050, "tail")}, ((255, 40, 140), (90, 240, 255)), (22, 14, 44))

if __name__ == "__main__": filamoth()

"""Design ideas for Kilnip and Filamoth, for myn to choose from. Each is a real model in godot/showcase/<name>.glb with a face sheet.
Delete the ones that are not chosen, and this file once the choice is built into a monster's own script.
Usage: python tools/sculpt/ideas.py [name ...]
"""
from seaside import *

def bricks(d, u, v, w=.150, h=.075, gap=.0075):
    """Cuts the joints of a brick wall into shape d. u runs along the wall and v up it."""
    row = np.floor(v / h); a = np.abs(((v / h) % 1) - .5) * h; b = np.abs(((u / w + .5 * (row % 2)) % 1) - .5) * w
    return np.where(np.minimum(h / 2 - a, w / 2 - b) < gap, d + .009, d)
def arch(x, y, w, h): return np.where(y > h, np.hypot(x, y - h) - w, np.maximum(np.abs(x) - w, -y))      # a doorway w to each side, straight up to h
def puffs(mouths):
    """Four puffs of smoke that leave the given chimney mouths in turn: parts and bones."""
    P, B = {}, []
    for i in range(4):
        c = V(*mouths[i % len(mouths)]); f = (lambda c: lambda p: smin(smin(L(p - c) - .055, L(p - c - V(.045, .02, .01)) - .038, .012), smin(L(p - c - V(-.04, .015, -.02)) - .040, L(p - c - V(0, -.035, .025)) - .036, .012), .012))(c)
        P[f"smoke_{i}"] = (f, tuple(map(float, c - .12)), tuple(map(float, c + .12)), .010, f"puff_{i}"); B.append((f"puff_{i}", 1, tuple(map(float, c))))
    return P, B
EMBER = ((190, 60, 20), (255, 206, 80))

# ---- Kilnip A: a dragon whelp that is a brick kiln, with chimneys for horns
def kilnip_dragon():
    head = lambda p: smin(ell(p, (0, .93, .03), (.290, .235, .245)), ell(p, (0, .855, .235), (.165, .100, .125)), .07); torso = lambda p: ell(p, (0, .42, 0), (.290, .320, .265))
    T = [(0, .28, -.20), (0, .17, -.42), (.06, .18, -.62), (.12, .32, -.74)]; tail = lambda p: rope(p, T, [.150, .105, .070, .045], .04, 5)
    legs = lambda p: smin(ell(sx(p), (.165, .075, .08), (.105, .078, .150)), cap(sx(p), (.17, .12, .02), (.17, .24, 0), .095), .05); arms = lambda p: rope(sx(p), [(.250, .52, .08), (.330, .42, .16), (.300, .35, .26)], [.062, .056, .058], .03, 4)
    body = lambda p: smin(smin(smin(smin(head(p), torso(p), .06), legs(p), .05), arms(p), .04), tail(p), .07)
    door = lambda p: arch(p[..., 0], p[..., 1] - .235, .118, .130); hole = lambda p: np.maximum(door(p), .10 - p[..., 2])
    ang = lambda p: np.arctan2(p[..., 0], p[..., 2])
    wall = lambda p: smax(bricks(np.abs(torso(p) - .004) - .014, ang(p) * .28, p[..., 1] - .02), np.maximum(np.maximum(.150 - p[..., 1], p[..., 1] - .640), np.maximum(-hole(p) + .03, .02 - p[..., 2] - .22)), .006)
    ringd = lambda p: np.maximum(np.abs(door(p) - .026) - .026, np.maximum(np.abs(torso(p) - .010) - .026, .10 - p[..., 2])); a_ = lambda p: np.arctan2(p[..., 0], p[..., 1] - .365)
    stones = lambda p: np.maximum(ringd(p), np.where(p[..., 1] > .365, .009 - np.abs(np.abs(((a_(p) / .45) % 1) - .5) - .5) * .06, .008 - np.abs(((p[..., 1] - .235) / .065 + .5) % 1 - .5) * .065))
    fire = lambda p: np.maximum(hole(p) - .002, np.abs(torso(p) - .001) - .006)
    bars = lambda p: np.maximum(np.maximum(hole(p), np.abs(torso(p) - .010) - .010), np.minimum.reduce([np.abs(p[..., 0] - x) for x in (-.06, 0, .06)] + [np.abs(p[..., 1] - .345)]) - .0085)
    drip = lambda p: 1.005 + .030 * np.sin(ang(p) * 5 + 1) + .045 * np.sin(ang(p) * 9 + .5) - .10 * np.clip(-p[..., 2] * 3, 0, 1); glaze = lambda p: smax(head(p) - .016, drip(p) - p[..., 1], .022)
    HN = V(.155, 1.105, -.03); hq = lambda p: tilt(sx(p), HN, -.14, -.42)
    horns = lambda p: (lambda q: smax(bricks(smin(disc(q, -.03, .235, .070, .01), disc(q, .195, .250, .088, .012), .012), np.arctan2(q[..., 0], q[..., 2]) * .07, q[..., 1], .073, .052, .0055), -disc(q, .12, .40, .050), .005))(hq(p)); glow = lambda p: disc(hq(p), .10, .185, .054)
    def wings(p):                                  # rows of roof tiles
        q = sx(p) - V(.150, .60, -.230); a, b = turn(q[..., 0], q[..., 1], .52); d = FAR(p); z = q[..., 2] + .16 * a
        for r in range(4):
            for c in range(4 - (r > 2)): x0 = .075 + .098 * c + .049 * (r % 2); y0 = .100 - .088 * r; l = .062; u, v = a - x0, b - y0 + .10 * (x0 - .1); d = np.minimum(d, np.maximum(np.maximum(np.abs(u) - .046, np.maximum(v - .055, np.where(v < -.02, np.hypot(u, v + .02) - .046, -9.))), np.abs(z - .012 * r + .10 * v - 1.6 * u * u * -1) - .013))
        return np.minimum(d, cap(np.stack([a, b, z], -1), (-.06, .02, 0), (.47, .135, 0), .032, .018))
    pot = lambda p: L((p - V(.125, .345, -.755)) * V(1, .9, 1)) - .072; tip = lambda p: smin(ell(p, (.13, .43, -.765), (.056, .070, .056)), cap(p, (.13, .46, -.765), (.115, .585, -.79), .042, .004), .03)
    nose = lambda p: L(sx(p) - V(.055, .895, .345)) - .017
    def claw(p): q = sx(p); return np.minimum.reduce([cap(q, (.165 + x, .045, .21), (.165 + x * 1.15, .020, .265), .027, .008) for x in (-.055, 0, .055)] + [cap(q, (.298 + x, .335, .300), (.298 + x, .295, .335), .020, .005) for x in (-.032, .008, .042)])
    fang = lambda p: cap(sx(p), (.085, .835, .325), (.083, .790, .335), .018, .004)
    S, SB = puffs([(.235, 1.36, -.075), (-.235, 1.36, -.075)])
    B = [("root", None, (0, 0, 0)), ("body", 0, (0, .16, 0)), ("head", 1, (0, .68, 0)), ("arm_l", 1, (.25, .52, .08)), ("arm_r", 1, (-.25, .52, .08)), ("leg_l", 0, (.16, .2, 0)), ("leg_r", 0, (-.16, .2, 0)), ("tail_1", 1, (0, .22, -.26)), ("wing_l", 1, (.15, .6, -.23)), ("wing_r", 1, (-.15, .6, -.23))] + [(n, 2, c) for n, _, c in SB]
    skin = limbs_skin(torso, [("arm_", arms, .06, lambda v: v[:, 1] < .60), ("leg_", legs, .07, lambda v: v[:, 1] < .30)], (.64, .74), ("tail_1", -.24, -.36))
    P = {"skin": (body, (-.42, -.01, -.82), (.42, 1.20, .40), .0098, skin), "brick": (wall, (-.33, .13, -.30), (.33, .67, .30), .0062, "body"), "stone": (stones, (-.19, .21, .10), (.19, .56, .31), .0055, "body"), "fire": (fire, (-.13, .22, .10), (.13, .50, .28), .0065, "body"), "bars": (bars, (-.13, .22, .10), (.13, .50, .30), .0052, "body"), "glaze": (glaze, (-.32, .85, -.24), (.32, 1.20, .33), .0075, "head"),
         "horn": (horns, (-.37, 1.02, -.17), (.37, 1.40, .08), .0056, "head"), "coal": (glow, (-.34, 1.12, -.14), (.34, 1.34, .05), .0070, "head"), "tile": (wings, (-.64, .20, -.36), (.64, .99, -.12), .0068, "wing_"), "pot": (pot, (.04, .26, -.84), (.21, .43, -.67), .0070, "tail_1"), "flame": (tip, (.05, .34, -.86), (.21, .61, -.68), .0065, "tail_1"), "nose": (nose, (-.08, .87, .31), (.08, .92, .37), .0045, "head"), "claw": (claw, (-.36, .0, .18), (.36, .37, .36), .0055, skin), "fang": (fang, (-.12, .77, .29), (.12, .87, .37), .0045, "head")} | S
    make("kilnip_dragon", B, P, (head, (-.235, .235), (.745, 1.040), dict(eye=(.142, .955, .054, .068), iris=EMBER, ink=(62, 26, 24), cheek=(.208, .868, (255, 130, 90)), mouth=(.830, "cat"), grin=.034), "head", .004))
def limbs_skin(core, limbs, neck, tail=None):
    """Weights: limbs (left and right by side) near their shape, then a tail behind z, then the head above the neck."""
    def f(v):
        rest = np.ones(len(v), np.float32); out = {}; c = core(v); side = ss(-.02, .02, v[:, 0])
        for n, g, k, mask in limbs: a = rest * np.clip(.5 + (c - g(v) - k * .3) / k, 0, 1) * mask(v); out[n + "l"] = a * side; out[n + "r"] = a * (1 - side); rest = rest - a
        if tail: a = rest * np.clip((tail[1] - v[:, 2]) / (tail[1] - tail[2]), 0, 1); out[tail[0]] = a; rest = rest - a
        h = ss(*neck, v[:, 1]); out["head"] = rest * h; out["body"] = rest * (1 - h); return out
    return f

# ---- Kilnip B: a potter's ram, wound out of one long coil of clay -------
def kilnip_ram():
    C = V(0, .50, -.10); rad = lambda p: np.hypot(p[..., 0], (p[..., 2] - C[2]) * .90); prof = lambda y: .335 * np.sqrt(np.clip(1 - ((y - .50) / .335) ** 2, 0, 1)) ** .8
    pot = lambda p: ell(p, (0, .50, -.10), (.335, .315, .370)); n = .078
    def coils(p):                                  # stacked rings, a little uneven, like a pot before it is smoothed
        a = np.arctan2(p[..., 0], p[..., 2] - C[2]); y = p[..., 1] + a / (2 * np.pi) * n; i = np.round((y - .235) / n); yc = .235 + i * n; d = np.hypot((rad(p) - prof(np.clip(yc, .2, .80))) , y - yc) - .046 - .004 * np.sin(a * 6 + i * 2)
        return np.where((i < -.5) | (i > 7.5), FAR(p) * 0 + .05, d) * .9
    holes_ = [(s * a, y) for s in (-1, 1) for a, y in ((1.05, .53), (1.75, .53), (1.40, .39), (1.40, .66))]
    def gems(p, r):
        a = np.arctan2(p[..., 0], p[..., 2] - C[2]); d = FAR(p)
        for b, y in holes_: d = np.minimum(d, (np.abs(a - b) * .34 + np.abs(p[..., 1] - y) * 1.0 - r) * .75)
        return d
    shell_ = lambda p: smax(smin(coils(p), pot(p) + .012, .012), -np.maximum(gems(p, .052), -.09 - pot(p)), .008); fire = lambda p: np.maximum(pot(p) + .040, -.075 - pot(p)); trim = lambda p: np.maximum(np.abs(gems(p, .060)) - .009, np.abs(pot(p) - .030) - .016)
    H = V(0, .74, .345); head = lambda p: smin(ell(p, tuple(H), (.195, .185, .180)), ell(p, (0, .665, .470), (.118, .098, .105)), .06); neck = lambda p: cap(p, (0, .55, .10), (0, .70, .27), .150, .125)
    face_ = lambda p: smin(head(p), neck(p), .05)
    ears = lambda p: (lambda q: ell(q, (.085, 0, 0), (.100, .040, .052)))(tilt(sx(p), (.165, .735, .300), 0, .30))
    def horns(p):                                  # clay rolled between two hands and curled up
        q = sx(p) - V(.225, .800, .265); k = np.linspace(0, 1, 34); a = 2.3 + 8.2 * k; r = .175 * (1 - k) ** .85 + .018; pts = [(.055 + .115 * t, R * np.cos(b), R * np.sin(b)) for t, b, R in zip(k, a, r)]; d = None
        for i, (A, B_) in enumerate(zip(pts, pts[1:])): w0, w1 = (.062 * (1 - .72 * t) for t in (k[i], k[i + 1])); c = cap(q, A, B_, w0, w1) - .004 * (i % 2); d = c if d is None else smin(d, c, .006)
        return d
    fringe = lambda p: smax(np.minimum.reduce([(lambda q: np.hypot(np.hypot(q[..., 0], q[..., 1]) - .034, q[..., 2]) - .020)(p - V(*c)) for c in ((0, .925, .390), (-.075, .915, .365), (.075, .915, .365), (-.036, .870, .465), (.040, .870, .465), (0, .955, .300))]), -9., .001)
    def legs(p, y0, y1): q = np.concatenate([np.abs(p[..., :1]), p[..., 1:2], np.abs(p[..., 2:] + .10)], -1); return cyl(q - V(.165, 0, .165), y0, y1, .066 if y0 > .05 else .074, .018)
    glaze = lambda p: smax(np.minimum(coils(p), pot(p) + .012) - .009, .690 - .035 * np.sin(np.arctan2(p[..., 0], p[..., 2] - C[2]) * 7) - .03 * np.sin(np.arctan2(p[..., 0], p[..., 2] - C[2]) * 4 + 1) - p[..., 1], .015); lid = lambda p: np.minimum(disc(p, .800, .850, .135, .02, (0, -.10)), smin(L(p - V(0, .905, -.10)) - .042, disc(p, .84, .89, .024, .005, (0, -.10)), .02))
    tail = lambda p: (lambda q: np.hypot(np.hypot(q[..., 1], q[..., 2]) - .048 + .010 * q[..., 0], q[..., 0]) - .030)(p - V(0, .56, -.51))
    nose = lambda p: ell(p, (0, .705, .572), (.040, .024, .018))
    S, SB = puffs([(.0, 1.00, -.10)]); B = [("root", None, (0, 0, 0)), ("body", 0, (0, .25, -.10)), ("head", 1, (0, .62, .20)), ("leg_l", 0, (.165, .25, -.10)), ("leg_r", 0, (-.165, .25, -.10)), ("tail_1", 1, (0, .56, -.44)), ("ear_l", 2, (.165, .735, .30)), ("ear_r", 2, (-.165, .735, .30))] + SB
    P = {"clay": (shell_, (-.43, .14, -.54), (.43, .87, .34), .0085, "body"), "fire": (fire, (-.34, .18, -.48), (.34, .82, .28), .0130, "body"), "trim": (trim, (-.42, .28, -.52), (.42, .76, .32), .0065, "body"), "glaze": (glaze, (-.40, .60, -.52), (.40, .88, .32), .0078, "body"), "lid": (lid, (-.15, .78, -.25), (.15, .96, .05), .0062, "body"), "face_skin": (face_, (-.21, .38, -.06), (.21, .94, .60), .0088, lambda v: (lambda h: {"head": h, "body": 1 - h})(ss(.10, .22, v[:, 2]))), "ear": (ears, (-.38, .60, .22), (.38, .84, .38), .0065, "ear_"),
         "horn": (horns, (-.48, .53, .02), (.48, 1.05, .52), .0068, "head"), "fringe": (fringe, (-.14, .80, .27), (.14, 1.01, .50), .0058, "head"), "leg": (lambda p: legs(p, .06, .30), (-.25, .05, -.36), (.25, .31, .16), .0085, "leg_"), "hoof": (lambda p: legs(p, .0, .085), (-.25, -.01, -.36), (.25, .10, .16), .0075, "leg_"), "tail": (tail, (-.04, .46, -.61), (.04, .66, -.41), .0065, "tail_1"), "nose": (nose, (-.05, .67, .55), (.05, .74, .60), .0045, "head")} | S
    make("kilnip_ram", B, P, (head, (-.165, .165), (.600, .860), dict(eye=(.098, .775, .044, .054), iris=EMBER, ink=(48, 22, 26), cheek=(.135, .690, (255, 140, 100)), mouth=(.640, "cat"), grin=.028), "head", .004))

# ---- Kilnip C: a salamander that carries a climbing kiln, room after room up its back
def kilnip_climber():
    D = [(.270, .420, .170), (-.060, .445, .215), (-.440, .490, .260)]                       # where each room stands, its floor and its size
    head = lambda p: smin(ell(p, (0, .400, .640), (.265, .170, .215)), ell(p, (0, .345, .760), (.225, .095, .130)), .06)
    trunk = lambda p: smin(rope(p, [(0, .30, .48), (0, .25, .18), (0, .27, -.20), (0, .27, -.55)], [.165, .200, .235, .200], .08, 4), head(p), .08); T = [(0, .25, -.62), (.04, .15, -.86), (.14, .13, -1.08), (.28, .20, -1.22)]; tail = lambda p: rope(p, T, [.165, .115, .070, .025], .04, 5)
    legs = lambda p: smin(smin(chain(sx(p), [(.16, .24, .32), (.325, .21, .36), (.350, .06, .42)], [.080, .065, .055], .03), ell(sx(p), (.355, .040, .455), (.075, .040, .085)), .03), smin(chain(sx(p), [(.18, .24, -.42), (.360, .21, -.44), (.390, .06, -.38)], [.095, .078, .062], .03), ell(sx(p), (.395, .040, -.345), (.080, .040, .090)), .03), .01)
    toes = lambda p: np.minimum.reduce([ell(sx(p), (x + d, .034, z + .075 - abs(d) * .35), (.026, .028, .034)) for x, z in ((.355, .455), (.395, -.345)) for d in (-.052, 0, .052)])
    body = lambda p: smin(smin(smin(trunk(p), tail(p), .08), legs(p), .05), toes(p), .02)
    dome = lambda p, i: (lambda z, y, r: ell(p, (0, y - .04, z), (r * 1.02, r * 1.12, r * .92)))(*D[i]); domes = lambda p: np.minimum.reduce([dome(p, i) for i in range(3)])
    door = lambda p, i: (lambda z, y, r: np.maximum(arch(p[..., 2] - z, p[..., 1] - y - .010, r * .36, r * .34), .05 - np.abs(p[..., 0])))(*D[i]); doors = lambda p: np.minimum.reduce([door(p, i) for i in range(3)])
    def wall(p):
        d = FAR(p)
        for i, (z, y, r) in enumerate(D): d = np.minimum(d, bricks(dome(p, i), np.arctan2(p[..., 0], p[..., 2] - z) * r, p[..., 1] - y, r * .52, .062, .0065))
        return smax(d, -np.maximum(doors(p), -.07 - domes(p)), .005)
    fire = lambda p: np.maximum(domes(p) + .035, doors(p) - .02); stone = lambda p: np.maximum(np.maximum(np.abs(doors(p) - .016) - .017, np.abs(domes(p) - .006) - .020), .06 - np.abs(p[..., 0]))
    CH = (-.440, -.0); ch = lambda p: p - V(0, .715, -.470)
    chimney = lambda p: (lambda q: smax(bricks(smin(disc(q, -.02, .33, .082, .01), disc(q, .29, .355, .104, .012), .012), np.arctan2(q[..., 0], q[..., 2]) * .082, q[..., 1], .086, .058, .006), -disc(q, .15, .60, .058), .005))(ch(p)); coal = lambda p: disc(ch(p), .12, .26, .062)
    glaze = lambda p: smax(np.minimum(domes(p), 9.) - .012, np.minimum.reduce([np.maximum(y + r * .62 + .028 * np.sin(np.arctan2(p[..., 0], p[..., 2] - z) * 5 + i) + .018 * np.sin(np.arctan2(p[..., 0], p[..., 2] - z) * 9) - p[..., 1], np.abs(p[..., 2] - z) - r * 1.05) for i, (z, y, r) in enumerate(D)]), .015)
    belly = lambda p: smax(np.abs(trunk(p) - .001) - .006, np.maximum(p[..., 1] - .300 - .05 * np.clip(p[..., 2] - .5, 0, 1), .42 - p[..., 2]), .005); spots = lambda p: np.maximum(np.abs(body(p)) - .006, np.minimum.reduce([L(sx(p) - V(*c)) - r for c, r in (((.13, .555, .60), .040), ((.21, .49, .52), .030), ((.33, .27, .34), .036), ((.36, .28, -.45), .046), ((.10, .28, -.80), .038), ((.03, .24, -.95), .030), ((.15, .20, -1.07), .022))]))
    ledge = lambda p: smax(np.abs(np.minimum.reduce([np.hypot(np.hypot(p[..., 0], (p[..., 2] - z) * 1.10) - r * 1.0, p[..., 1] - y + .03) for z, y, r in D])) - .024, -9., .001)
    S, SB = puffs([(0, 1.13, -.470)]); B = [("root", None, (0, 0, 0)), ("body", 0, (0, .24, 0)), ("head", 1, (0, .36, .48)), ("leg_l", 0, (.2, .24, .0)), ("leg_r", 0, (-.2, .24, .0)), ("tail_1", 1, (0, .22, -.66)), ("tail_2", 5, (.06, .14, -.94))] + SB
    def skin(v): z = v[:, 2]; h = ss(.42, .56, z) * (np.abs(v[:, 0]) < .30) ; leg = np.clip(.5 + (trunk(v) - legs(v) - .02) / .08, 0, 1) * (1 - h); side = ss(-.02, .02, v[:, 0]); r = 1 - h - leg; t2 = np.clip((-z - .88) / .14, 0, 1) * r; t1 = np.clip((-z - .62) / .14, 0, 1) * r - t2; return {"head": h * 1., "leg_l": leg * side, "leg_r": leg * (1 - side), "tail_1": t1, "tail_2": t2, "body": r - t1 - t2}
    X = ((-.30, .24, -.74), (.30, .84, .48)); P = {"skin": (body, (-.50, -.01, -1.27), (.50, .62, .92), .0105, skin), "belly": (belly, (-.28, .10, .38), (.28, .36, .92), .0080, skin), "spot": (spots, (-.46, .10, -1.12), (.46, .64, .68), .0072, skin), "brick": (wall, *X, .0070, "body"), "fire": (fire, (-.27, .28, -.62), (.27, .68, .40), .0100, "body"), "stone": (stone, *X, .0065, "body"), "ledge": (ledge, (-.31, .34, -.74), (.31, .52, .48), .0075, "body"),
         "glaze": (glaze, *X, .0075, "body"), "horn": (chimney, (-.12, .68, -.59), (.12, 1.09, -.35), .0058, "body"), "coal": (coal, (-.08, .80, -.55), (.08, .96, -.39), .0070, "body")} | S
    make("kilnip_climber", B, P, (head, (-.235, .235), (.300, .520), dict(eye=(.150, .445, .046, .056), iris=EMBER, ink=(62, 26, 24), cheek=(.205, .370, (255, 130, 90)), mouth=(.345, "wide"), grin=.050, depth=(.45, 1.0)), "head", .005))

# ---- the three moths share a body --------------------------------------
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

# ---- Filamoth A: a chandelier that learned to fly ----------------------
def filamoth_chandelier():
    A = [((.09, .72, -.12), (.32, .80, -.19), (.52, 1.02, -.22), (.72, 1.16, -.26)), ((.09, .68, -.12), (.32, .66, -.18), (.55, .76, -.22), (.80, .84, -.28)), ((.09, .62, -.12), (.26, .50, -.17), (.42, .50, -.20), (.56, .58, -.23))]
    def arms(p):
        q = sx(p); d = FAR(p)
        for a in A: d = np.minimum(d, rope(q, a, [.024, .017, .015, .015], .01, 6)); e = V(*a[-1]); r = np.hypot(q[..., 0] - e[0], q[..., 2] - e[2]); d = np.minimum(d, np.maximum(r - .052 + .4 * np.abs(q[..., 1] - e[1] - .018), np.abs(q[..., 1] - e[1] - .008) - .020)); c = V(*a[1]); y, x = q[..., 1] - c[1] + .055, q[..., 0] - c[0]; d = np.minimum(d, np.hypot(np.hypot(x, y) - .045, q[..., 2] - c[2]) - .011)
        return d
    E = [a[-1] for a in A]; candle = lambda p: np.minimum.reduce([cyl(sx(p) - V(e[0], 0, e[2]), e[1] + .02, e[1] + .12, .026, .008) for e in E]); flame = lambda p: np.minimum.reduce([smin(ell(sx(p), (e[0], e[1] + .160, e[2]), (.030, .040, .030)), cap(sx(p), (e[0], e[1] + .18, e[2]), (e[0], e[1] + .245, e[2]), .020, .003), .015) for e in E])
    def gem(q, s): r = np.hypot(q[..., 0], q[..., 2]); a = np.arctan2(q[..., 0], q[..., 2]); f = r * np.cos(((a / (np.pi / 3) + .5) % 1 - .5) * np.pi / 3); y = q[..., 1]; return np.maximum(f * .9 + y * .38, f * .75 - y * .75) - s * .42
    hang = []                                      # strings of drops along every arm: a curtain that makes the wing
    for a in A:
        pts = np.array(smooth(a, 8))
        for i, c in enumerate(pts[5:]): n = (3, 4, 3)[A.index(a)] - (i % 2); hang += [(c - V(0, .050 + .058 * j, 0), .030 - .003 * j if j < n - 1 else .046) for j in range(n)]
    SW = [((A[0][i][0] + .02, A[0][i][1], A[0][i][2])) for i in (2, 3)]
    def drops(k): return lambda p: (lambda q: np.minimum.reduce([gem(q - np.asarray(c, np.float32), s) for i, (c, s) in enumerate(hang) if i % 2 == k]))(sx(p))
    crown = lambda p: np.minimum(ring(p, 1.115, .170, .018, (0, .01)), np.minimum.reduce([cap(p, (.17 * np.sin(a), 1.115, .01 + .17 * np.cos(a)), (.235 * np.sin(a), 1.165, .01 + .235 * np.cos(a)), .013, .012) for a in np.linspace(0, 2 * np.pi, 7)[:-1] + .52] + [disc(p, 1.160, 1.182, .034, .005, (.235 * np.sin(a), .01 + .235 * np.cos(a))) for a in np.linspace(0, 2 * np.pi, 7)[:-1] + .52]))
    cw = lambda p: np.minimum.reduce([disc(p, 1.18, 1.25, .019, .005, (.235 * np.sin(a), .01 + .235 * np.cos(a))) for a in np.linspace(0, 2 * np.pi, 7)[:-1] + .52]); cf = lambda p: np.minimum.reduce([smin(ell(p, (.235 * np.sin(a), 1.280, .01 + .235 * np.cos(a)), (.022, .030, .022)), cap(p, (.235 * np.sin(a), 1.29, .01 + .235 * np.cos(a)), (.235 * np.sin(a), 1.345, .01 + .235 * np.cos(a)), .015, .003), .01) for a in np.linspace(0, 2 * np.pi, 7)[:-1] + .52])
    bowl = lambda p: np.minimum.reduce([smax(np.hypot(p[..., 0], p[..., 2]) - .165 + 1.1 * np.clip(.43 - p[..., 1], 0, 1), np.abs(p[..., 1] - .405) - .040, .01), ring(p, .440, .165, .016), L(p - V(0, .355, 0)) - .038])
    pend = lambda p: np.minimum.reduce([gem(p - V(0, .235, 0), .125)] + [gem(p - V(.150 * np.sin(a), .355, .150 * np.cos(a)), .058) for a in np.linspace(0, 2 * np.pi, 9)[:-1]])
    W = ((-.86, .28, -.36), (.86, 1.46, -.06)); moth("filamoth_chandelier", {"brass": (arms, *W, .0068, "wing_"), "wax": (candle, *W, .0080, "wing_"), "flame": (flame, *W, .0072, "wing_"), "drop_a": (drops(0), *W, .0068, "wing_"), "drop_b": (drops(1), *W, .0068, "wing_"), "crown": (crown, (-.30, 1.07, -.26), (.30, 1.20, .29), .0058, "head"), "wax_b": (cw, (-.27, 1.16, -.26), (.27, 1.27, .28), .0060, "head"), "flame_b": (cf, (-.27, 1.23, -.26), (.27, 1.36, .28), .0060, "head"), "bowl": (bowl, (-.20, .30, -.20), (.20, .48, .20), .0065, "tail"), "drop_c": (pend, (-.24, .06, -.24), (.24, .43, .24), .0068, "tail")}, ((120, 60, 150), (255, 200, 120)), (58, 30, 62))

# ---- Filamoth B: the last neon sign in town ----------------------------
def filamoth_neon():
    tube = lambda e, w, r=.015: np.hypot(e, w) - r
    def cyan(p): a, b = pane(p, *UP), pane(p, *LOW); return np.minimum(tube(a[0], a[1]), tube(b[0], b[1]))
    def pink(p):
        a, b = pane(p, *UP), pane(p, *LOW); star = lambda x, y, r: (lambda t, q: np.hypot(x, y) - r * (.62 + .38 * np.cos(t * 5)))(np.arctan2(x, y), 0)
        return np.minimum.reduce([tube(a[0] + .062, a[1], .012), tube(star(a[2] - .10, a[3], .115) * .7, a[1], .012), tube(b[0] + .055, b[1], .012)])
    def gold(p): a, b = pane(p, *UP), pane(p, *LOW); veins = np.minimum.reduce([np.maximum(np.abs(a[3] - s * (a[2] + .36) * .28), np.maximum(a[2] + .02, -.31 - a[2])) for s in (-1, 0, 1)]); return np.minimum(np.hypot(np.maximum(veins, 0), a[1]) - .011, np.minimum(tube(np.hypot(b[2] - .06, b[3]) - .055, b[1], .012), tube(np.hypot(b[2] + .10, b[3]) - .030, b[1], .011)))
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
    moth("filamoth_neon", {"tube_a": (cyan, *W, .0062, by), "tube_b": (pink, *W, .0055, by), "tube_c": (gold, *W, .0055, by), "board": (board, *W, .0075, by), "clip": (clips, *W, .0070, by), "tube_d": (ants, (-.37, 1.08, .0), (.37, 1.39, .14), .0055, "ant_"), "cap": (caps_, (-.31, 1.05, .02), (.31, 1.26, .14), .0055, "ant_"), "box": (box, (-.13, .46, -.25), (.13, .74, -.10), .0065, "body"), "belly": (abd, (-.16, .12, -.16), (.16, .60, .16), .0082, "tail"), "tube_e": (bands, (-.17, .22, -.17), (.17, .50, .17), .0055, "tail"), "cord": (cord, (-.10, -.14, -.26), (.13, .20, .05), .0060, "tail"), "plug": (plug, (-.23, -.16, -.27), (.0, -.04, -.17), .0050, "tail")}, ((255, 40, 140), (90, 240, 255)), (22, 14, 44))

# ---- Filamoth C: a night at the pictures: film reels, popcorn and a projector
def filamoth_film():
    R = [((.470, 1.000), .285), ((.375, .455), .200)]
    def plane(p, c): q = sx(p); return q[..., 0] - c[0], q[..., 1] - c[1], q[..., 2] + .13 + .16 * (q[..., 0] - .1)
    def reel(p):
        d = FAR(p)
        for c, r in R:
            x, y, z = plane(p, c); h = np.hypot(x, y); a = np.arctan2(x, y); k = (a / (2 * np.pi / 5) + .5) % 1 - .5; b = k * 2 * np.pi / 5; hole = np.hypot(h * np.cos(b) - r * .56, h * np.sin(b)) - r * .235; f = smax(np.maximum(h - r, -hole), np.abs(np.abs(z) - .040) - .008, .005); d = np.minimum(d, np.minimum(f, np.minimum(np.maximum(np.abs(h - r) - .010, np.abs(np.abs(z) - .040) - .014), np.maximum(h - r * .20, np.abs(z) - .058))))
        return d
    def film(p):                                   # wound on the reels, and a loose end that trails behind
        d = FAR(p)
        for c, r in R: x, y, z = plane(p, c); h = np.hypot(x, y); d = np.minimum(d, np.maximum(np.maximum(h - r * .84, r * .30 - h), np.abs(z) - .030))
        return d
    RB = [np.array(smooth(q, 8)) for q in (((.30, .28, -.17), (.36, .12, -.20), (.24, -.02, -.24), (.30, -.18, -.28), (.42, -.26, -.30)),)]
    def strip(p, part):
        q = sx(p); P_ = RB[0]; best, U, S_ = FAR(p) * 9, FAR(p), FAR(p); run = 0.
        for a, b in zip(P_, P_[1:]):
            a, b = a.astype(np.float32), b.astype(np.float32); t = b - a; l = np.linalg.norm(t); t = t / l; s = (q - a) @ t; sc = np.clip(s, 0, l); w = V(0, 0, 1.); w = w - t * (w @ t); w /= np.linalg.norm(w); n = np.cross(t, w); e = q - a - sc[..., None] * t; u, v = e @ w, e @ n; dist = np.hypot(np.hypot(np.maximum(np.abs(u) - .062, 0), v), s - sc); m = dist < best; best = np.where(m, dist, best); U = np.where(m, u, U); S_ = np.where(m, run + sc, S_); run += l
        if part == 0: return best - .007
        if part == 1: return np.maximum(best - .0095, np.maximum(np.abs(np.abs(U) - .051) - .0065, np.abs(((S_ / .030) % 1) - .5) * .030 - .0080))
        return np.maximum(best - .0095, np.maximum(np.abs(U) - .036, np.abs(((S_ / .085) % 1) - .5) * .085 - .034))
    rng = np.random.default_rng(4); K = [(r * np.sin(a), y, .02 + r * np.cos(a), s) for r, y, s, n, o in ((.205, .690, .052, 13, 0), (.175, .750, .046, 11, .3), (.235, .640, .044, 14, .1)) for a in np.linspace(0, 2 * np.pi, n + 1)[:-1] + o]; J = rng.uniform(-.014, .014, (len(K), 3))
    def corn(p, k=0):                              # popcorn: a ruff of it, spilling over the rim of its bucket
        d = FAR(p)
        for i, ((x, y, z, s), j) in enumerate(zip(K, J)):
            c = V(x, y, z) + j.astype(np.float32); q = p - c; near = L(q) < .12
            if not near.any(): continue
            e = np.minimum.reduce([L(q - s * V(*o)) - s * r for o, r in (((.45, .30, .2), .62), ((-.45, .25, .3), .60), ((0, .55, -.3), .58), ((.1, -.35, .45), .55), ((-.1, .1, -.5), .55))] ) if k == 0 else L(q - s * V(.05, .25, .62)) - s * .34; d = np.minimum(d, np.where(near, e, 9.))
        return d
    rb = lambda y: .118 + .24 * np.clip(y - .22, 0, 1); rr = lambda p: np.hypot(p[..., 0], p[..., 2]); a7 = lambda p: np.abs(((np.arctan2(p[..., 0], p[..., 2]) / (2 * np.pi) * 10) % 1) - .5)
    tub = lambda p: smax(rr(p) - rb(p[..., 1]) - .005 * np.cos(np.arctan2(p[..., 0], p[..., 2]) * 20), np.maximum(.22 - p[..., 1], p[..., 1] - .635 - .018 * np.abs(np.cos(np.arctan2(p[..., 0], p[..., 2]) * 10))) , .008) * .95; stripes = lambda p: np.maximum(np.abs(tub(p)) - .0055, np.maximum((a7(p) - .25) * .10, .235 - p[..., 1]))
    lens = lambda p: (lambda r, z: np.minimum(np.maximum(np.maximum(r - .078, .058 - r), np.abs(z - .195) - .055), np.maximum(np.maximum(r - .088, .058 - r), np.abs(z - .245) - .013)))(np.hypot(p[..., 0], p[..., 1] - .425), p[..., 2]); beam = lambda p: smax(L(p - V(0, .425, .165)) - .080, np.hypot(p[..., 0], p[..., 1] - .425) - .060, .004)
    ants = lambda p: np.minimum(rope(sx(p), [(.08, 1.11, .05), (.14, 1.25, .06), (.24, 1.33, .08)], [.017, .014, .012], .006, 5), 9.); ends = lambda p: (lambda q: np.maximum(np.hypot(q[..., 0], q[..., 1]) - .055, np.abs(q[..., 2]) - .018))(sx(p) - V(.255, 1.345, .085)); hub = lambda p: (np.minimum.reduce([(lambda x, y, z: np.maximum(np.hypot(x, y) - r * .10, np.abs(z) - .066))(*plane(p, c)) for c, r in R]))
    bow = lambda p: (lambda x, y: np.minimum(smax(np.maximum(np.abs(y) - .018 - .42 * np.clip(x - .01, 0, .09), x - .105), np.abs(p[..., 2] - .030) - .026, .008), L((p - V(-.13, 1.135, .035)) * V(1, 1, .9)) - .026))(*((lambda a, b: (np.abs(a), b))(*turn(p[..., 0] + .13, p[..., 1] - 1.135, .35))))
    W = ((-.78, .22, -.36), (.78, 1.30, -.04)); by = lambda v: (lambda s, h: {"wing_l": s * h, "wing_r": (1 - s) * h, "hind_l": s * (1 - h), "hind_r": (1 - s) * (1 - h)})((v[:, 0] > 0) * 1., (v[:, 1] > .685) * 1.); SP = ((-.52, -.34, -.40), (.52, .34, -.09)); N = ((-.31, .56, -.29), (.31, .84, .33))
    moth("filamoth_film", {"reel": (reel, *W, .0068, by), "film": (film, *W, .0085, by), "strip": (lambda p: strip(p, 0), *SP, .0062, "hind_"), "hole": (lambda p: strip(p, 1), *SP, .0050, "hind_"), "frame": (lambda p: strip(p, 2), *SP, .0055, "hind_"), "corn": (corn, *N, .0070, "body"), "butter": (lambda p: corn(p, 1), *N, .0062, "body"), "tub": (tub, (-.25, .20, -.25), (.25, .67, .25), .0078, "tail"), "stripe": (stripes, (-.25, .20, -.25), (.25, .67, .25), .0062, "tail"), "lens": (lens, (-.10, .32, .13), (.10, .53, .27), .0052, "tail"), "beam": (beam, (-.07, .35, .17), (.07, .50, .26), .0055, "tail"), "ant": (ants, (-.28, 1.08, .0), (.28, 1.38, .12), .0060, "ant_"), "can": (ends, (-.32, 1.28, .05), (.32, 1.41, .12), .0055, "ant_"), "hub": (hub, (-.60, .40, -.32), (.60, 1.38, .13), .0065, by), "bow": (bow, (-.26, 1.04, -.02), (.0, 1.23, .09), .0052, "head")}, ((150, 24, 40), (255, 190, 90)), (54, 22, 36), ruffled=False)

ALL = ("kilnip_dragon", "kilnip_ram", "kilnip_climber", "filamoth_chandelier", "filamoth_neon", "filamoth_film")
if __name__ == "__main__":
    for n in sys.argv[1:] or ALL: globals()[n]()

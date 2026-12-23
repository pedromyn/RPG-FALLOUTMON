"""Eight more trainers to meet on the roads of Act 2. Pictures first: the owner has not said yes to them.

They belong to no country and no region, as the owner asked (23 December 2026): one band of wanderers in the same clothes.
All wear the kit: a cream shirt, a coat with gold trim and pointed tails, a cowl, dark trousers, a brown belt with a gold
diamond, brown boots, and scraps of steel on one shoulder, one forearm and one shin. Each has a colour, a cut and one thing
made from old-world scrap to know them by:

cael   teal     flies a kite sewn from rags         sleeveless vest
luma   orange   plays a washing-machine drum        short open jacket
fen    green    carries lamps: car, street, house   long coat
sela   red      walks the old power lines           closed tunic, tails like petals
jaz    violet   does tricks with giant cards        tailcoat
rixa   pink     does stunts with a lit road arrow   cropped jacket, short tails
bram   blue     drills wells with a ground auger    big open coat, sleeves to the elbow
lis    ice      follows lights in the sky           closed coat, a scarf that glows

Faces in full view, nothing worn on the head. Usage: python tools/sculpt/act2_trainers.py <folder with the samples> [names]
Needs what trainers.py needs. Colours are in godot/showcase/act2_trainers.gd.
"""
import trainers as T
from trainers import *
from wild_raiders import TAU, Coat, belt_, boots, slacks, strand, tail_of_hair

def sizes(s): return s.at["C_Hips"][1], s.at["C_Neck"][1], V(*s.at["C_Head"]), s.at["R_LowerArm"][1]
def shirt(P, s, w, top, wide=.165, out=.0085, name="shirt"):
    n = s.at["C_Neck"][1]; P[name] = Part(lambda p: trunk(s, p, out, w - .03, n + top, wide, .0055), (-wide - .03, w - .06, -.21), (wide + .03, n + max(top, 0) + .03, .19), .0056, "body")
def gloves(P, s, x0, x1, name="gloves", out=.005): a = s.at["R_LowerArm"][1]; P[name] = Part(lambda p: sleeve(s, p, out, x0, x1, .005), (-x1 - .03, a - .11, -.11), (x1 + .03, a + .09, .09), .0046, "body")
def strap(P, s, a, b, out=.030, w=.016, name="strap"):
    """A strap round the body in the plane through a and b (sideways, height)."""
    a, b = V(*a, 0), V(*b, 0); u = (b - a) / L(b - a); n = V(-u[1], u[0], 0); y0, y1 = sorted((a[1], b[1])); wide = max(abs(a[0]), abs(b[0])) + .02
    P[name] = Part(lambda p: both(np.abs(s.skin(p) - out) - .0055, np.abs((p - a) @ n) - w, np.abs(X(p)) - wide, y0 - Y(p), Y(p) - y1), (-wide - .02, y0 - .02, -.24), (wide + .02, y1 + .02, .22), .0048, "body", .3)

# ---- the clothes they share ---------------------------------------------------------------------------
def kit(P, s, w, arm_out=.012, cowl=True):
    """Everything but the coat. arm_out is how far the vambrace lies from the arm: more over a sleeve."""
    hip, neck, h, arm = sizes(s); big = s.at["R_Hand"][0] > .58; x0, x1 = (.435, .535) if big else (.385, .465)
    shirt(P, s, w, .002, .165 if big else .135); slacks(P, s, .28, .009, .006); belt_(P, s, w, .022, .026)
    z = -s.reach(w, .038); diamond_ = lambda q: (np.abs(X(q)) + np.abs(Y(q))) * .707; P["buckle"] = Part(lambda p: (lambda q: both(diamond_(q) - .027, np.abs(Z(q)) - .010))(at(p, 0, w, z)), (-.06, w - .06, z - .04), (.06, w + .06, z + .04), .0034, "C_Hips", .4)
    front = lambda p: np.arctan2(X(p) - .055, -Z(p) + .01); top = lambda p: .335 + .035 * cos(front(p)); boots(P, s, top, lambda p: both(np.abs(s.leg(p) - .025) - .0085, np.abs(Y(p) - top(p) + .006) - .0085))
    fx, _, fz = s.at["R_Foot"]      # steel on one shin, one forearm and one shoulder, each plate with a gold edge
    wrap_ = lambda p: np.abs(np.arctan2(X(p) - fx - .006, fz - Z(p))); shin = lambda p: both((wrap_(p) - 1.35) * .05, np.abs(Y(p) - .240) - .125 + .045 * wrap_(p)); P["greave"] = Part(lambda p: smax(np.abs(s.leg(p) - .025) - .0065, shin(p), .004), *LEG(.10, .39), .0050, "R", .3); P["greave_line"] = Part(lambda p: both(np.abs(s.leg(p) - .026) - .0090, np.abs(shin(p) + .004) - .0045), *LEG(.10, .39), .0042, "R", .3)
    B = ((x0 - .03, arm - .13, -.13), (x1 + .03, arm + .13, .13)); P["vambrace"] = Part(lambda p: smax(np.abs(s.skin(p) - arm_out) - .0065, both(x0 - X(p), X(p) - x1), .004), *B, .0048, "body", .28); P["vambrace_line"] = Part(lambda p: both(np.abs(s.skin(p) - arm_out - .001) - .0095, low(np.abs(X(p) - x0 - .006) - .006, np.abs(X(p) - x1 + .006) - .006, np.abs(X(p) - (x0 + x1) / 2) - .004)), *B, .0040, "body", .3)
    a0 = .150 if big else .128; over = lambda p: np.arctan2(Z(p) - .005, Y(p) - arm + .02)
    def plate(p, k, line=False): x = -X(p) - a0 - .040 * k; a = np.abs(over(p)); e = both(-x, x - .062 + .012 * a ** 2, (a - 1.45 + .10 * k) * .06); return both(np.abs(s.skin(p) - .046 + .007 * k) - (.0088 if line else .0060), np.abs(e + .004) - .0042 if line else e)
    SB = ((-a0 - .19, arm - .12, -.16), (-a0 + .03, arm + .17, .16)); P["plate"] = Part(lambda p: low(*[plate(p, k) for k in range(3)]), *SB, .0048, "body", .3); P["plate_line"] = Part(lambda p: low(*[plate(p, k, True) for k in range(3)]), *SB, .0040, "body", .3)
    if cowl: n = neck + .004; P["cowl"] = Part(lambda p: (lambda r, a: low(*[np.hypot(r - q, (Y(p) - n - y - .16 * (Z(p) - .006)) * .80) - t - .0030 * sin(a * 5 + Y(p) * 70 + y * 90) for q, y, t in ((.080, .016, .024), (.098, -.012, .024))]))(np.hypot(X(p) / 1.04, Z(p) - .008), around(p)), (-.17, neck - .08, -.16), (.17, neck + .09, .17), .0048, "C_UpperChest", .25)
def tails_(P, w, hem, start, deep, f=1., folds=6): P_ = [(w, .172 * f, .150 * f), (w - .10, .196 * f, .176 * f), (w - .32, .240 * f, .238 * f), (w - .72, .300 * f, .318 * f)]; coat_tails(P, "tail", w, P_, hem, start, (-.36, w - deep, -.36), (.36, w + .02, .37), folds=folds)
def vest(P, s, gap, bottom, wide, out=.018):
    """A coat without sleeves."""
    neck = s.at["C_Neck"][1]; edge = lambda p: both(bottom - Y(p), np.abs(X(p)) - wide, Y(p) - neck - .002, np.where(Z(p) < 0, gap(p) - np.abs(X(p)), -9.)); B = ((-wide - .03, bottom - .03, -.24), (wide + .03, neck + .04, .21))
    P["coat"] = Part(lambda p: smax(np.abs(s.skin(p) - out) - .0070, edge(p), .005), *B, .0056, "body"); P["coat_line"] = Part(lambda p: both(np.abs(s.skin(p) - out) - .0100, edge(p), low(np.where(Z(p) < 0, np.abs(np.abs(X(p)) - gap(p) - .009) - .009, 9.), np.abs(np.abs(X(p)) - wide + .010) - .009)), *B, .0042, "body", .3)
def lapels(s, half, neck_open, w): neck = s.at["C_Neck"][1]; return lambda p: half + neck_open * clip(Y(p) - neck + .18, 0, .12) + .25 * clip(w + .08 - Y(p), 0, .2)

# ---- the eight ----------------------------------------------------------------------------------------
def cael(s):
    P = {}; hip, neck, h, arm = sizes(s); w = hip + .035; kit(P, s, w); vest(P, s, lapels(s, .052, .45, w), w, .200)
    tails_(P, w, points(5, hip - .44, .16), .75, .56); gloves(P, s, .455, .600, "wrap", .0065); P["vambrace"].on = P["vambrace_line"].on = "R_LowerArm"
    # the reel with his line
    c = V(.205, hip - .035, .005); P["reel"] = Part(lambda p: (lambda q: low(disc(at(q, .030, 0, 0), .058, .006, 0), disc(at(q, -.030, 0, 0), .058, .006, 0), cap(q, (-.05, 0, 0), (.055, 0, 0), .012)))(at(p, *c)), c - .08, c + .08, .0044, "C_Hips", .3); P["line"] = Part(lambda p: (lambda q: disc(q, .044 + .002 * sin(X(q) * 700), .025, 0))(at(p, *c)), c - .07, c + .07, .0044, "C_Hips", .3)
    # the kite, sewn from four rags
    o = V(0, neck - .14, .215); q_ = lambda p: turn(at(p, *o), 2, -.30); wide, up, down = .37, .31, .50
    def kite(p):                                  # across, up, distance to its edge, height above its sheet
        q = q_(p); u, v = X(q), Y(q); return u, v, (np.abs(u) / wide + np.where(v > 0, v / up, -v / down) - 1) * .24, Z(q) - .55 * u * u - .02
    KB = ((-.52, neck - .70, .14), (.52, neck + .26, .42))
    for k in range(4): P[f"kite{'abcd'[k]}"] = Part(lambda p, k=k: (lambda u, v, e, z: both(np.abs(z) - .0042, e, (u if k in (0, 2) else -u) , (v if k in (0, 1) else -v)))(*kite(p)), *KB, .0056, "C_UpperChest", .15)
    P["spar"] = Part(lambda p: (lambda u, v, e, z: both(low(np.hypot(u, z), np.hypot(v, z)) - .0085, e - .010))(*kite(p)), *KB, .0050, "C_UpperChest", .3); P["kite_edge"] = Part(lambda p: (lambda u, v, e, z: both(np.abs(e + .004) - .0075, np.abs(z) - .0075))(*kite(p)), *KB, .0050, "C_UpperChest", .25)
    P["mark"] = Part(lambda p: (lambda u, v, e, z: both(np.abs(np.abs(u) + np.abs(v) - .105) * .707 - .012, np.abs(z) - .0110))(*kite(p)), *KB, .0046, "C_UpperChest", .3); P["stitch"] = Part(lambda p: (lambda u, v, e, z: both(np.hypot(np.abs(e + .040) , 0) - .0045, (np.abs((u - v) / .034 % 1 - .5) - .28) * .034, np.abs(z) - .0080))(*kite(p)), *KB, .0042, "C_UpperChest", .35)
    foot = o + V(-down * sin(.30), -down * cos(.30), .03); tail = [foot + V(*d) for d in ((0, .02, 0), (-.03, -.09, .05), (.03, -.20, .08), (-.03, -.31, .11), (.02, -.42, .15), (-.03, -.50, .20))]
    P["string"] = Part(lambda p: rope(p, tail, (.0050, .0050)), np.min(tail, 0) - .03, np.max(tail, 0) + .03, .0040, "C_UpperChest", .35)
    P["bow"] = Part(lambda p: low(*[(lambda q: both(smax(np.abs(Y(q)) - .010 - .42 * np.abs(X(q)), np.abs(X(q)) - .052, .004), np.abs(Z(q)) - .0050))(turn(at(p, *c), 2, a)) for c, a in zip(tail[1:], (.5, -.4, .5, -.3, .4))]), np.min(tail, 0) - .07, np.max(tail, 0) + .07, .0046, "C_UpperChest", .3)
    # locks, bound behind the head
    root = h + V(0, .120, .100); tail_of_hair(P, root, [([(0, 0, 0), (x * .6, .045, .035), (x * 1.3, -.005, .070), (x * 1.7, -.080, .062), (x * 1.8, -.150 - z, .045)], .0165) for x, z in ((-.075, .0), (-.050, .03), (-.024, .01), (.004, .04), (.030, .0), (.054, .03), (.078, .01))]); P["tie"] = Part(lambda p: np.hypot(np.hypot(X(p) - root[0], (Y(p) - root[1] - .014) * .8 - (Z(p) - root[2] - .030) * .5) - .028, (Z(p) - root[2] - .030) * .8 + (Y(p) - root[1] - .014) * .5) - .010, root - .06, root + .08, .0036, "C_Head", .4)
    return P
def luma(s):
    P = {}; hip, neck, h, arm = sizes(s); w = hip + .030; kit(P, s, w, .030); Coat(P, s, lapels(s, .058, .30, 0), w + .085, .480, flare=.012, line=.009); tails_(P, w, lambda th: points(5, hip - .30, .14)(th) - .26 * clip((np.abs(th) - 1.2) / 1.9, 0, 1), .70, .66, .90); gloves(P, s, .490, .528)
    # the drum across her back: the drum of an old washing machine, with a skin at either end
    o, axis = V(0, hip + .20, .235), V(1, .42, 0); q_ = lambda p: frame(p, o, axis); R, H = .125, .205
    P["drum"] = Part(lambda p: (lambda q: low(smax(np.hypot(X(q), Y(q)) - R, np.abs(Z(q)) - H, .006), *[np.hypot(np.hypot(X(q), Y(q)) - R, Z(q) - z) - .007 for z in (-.065, .065)]))(q_(p)), o - V(.29, .26, .15), o + V(.29, .26, .15), .0060, "C_UpperChest", .2)
    P["drum_rim"] = Part(lambda p: (lambda q: low(both(np.abs(np.hypot(X(q), Y(q)) - R - .006) - .0075, np.abs(np.abs(Z(q)) - H + .004) - .016), both(np.hypot((np.arctan2(Y(q), X(q)) / TAU * 10 % 1 - .5) * TAU / 10 * R, np.hypot(X(q), Y(q)) - R - .007) - .0052, np.abs(Z(q)) - H)))(q_(p)), o - V(.30, .27, .16), o + V(.30, .27, .16), .0050, "C_UpperChest", .22)
    P["drum_skin"] = Part(lambda p: (lambda q: smax(np.hypot(X(q), Y(q)) - R + .004, np.abs(np.abs(Z(q)) - H) - .006, .003))(q_(p)), o - V(.29, .26, .15), o + V(.29, .26, .15), .0056, "C_UpperChest", .2)
    P["hole"] = Part(lambda p: (lambda q: both(np.hypot((np.arctan2(Y(q), X(q)) / TAU * 20 % 1 - .5) * TAU / 20 * R, (np.abs(np.abs(Z(q)) - .035) / .062 % 1 - .5) * .062) - .0095, np.abs(np.hypot(X(q), Y(q)) - R) - .0040, np.abs(Z(q)) - .155))(q_(p)), o - V(.29, .26, .15), o + V(.29, .26, .15), .0044, "C_UpperChest", .3)
    sticks = [(V(x * .10, hip + .10, .375), V(x * -.215, neck + .115, .300)) for x in (-1, 1)]; P["stick"] = Part(lambda p: low(*[cap(p, a, b, .0095, .0085) for a, b in sticks]), (-.25, hip + .06, .26), (.25, neck + .15, .41), .0046, "C_UpperChest", .3); P["mallet"] = Part(lambda p: low(*[L((p - b) * V(1, 1.1, 1)) - .036 - .0016 * sin(Y(p) * 300) for a, b in sticks]), (-.27, neck + .06, .24), (.27, neck + .17, .36), .0048, "C_UpperChest", .3)
    strap(P, s, (-.165, w + .035), (.088, neck + .012), .031, .015)
    # curls: small balls of hair all round the head, the face left free
    rng = np.random.default_rng(7); c0 = h + V(0, .092, .038); balls = []
    for i in range(150):
        z = 1 - 2 * (i + .5) / 150; a = i * 2.39996; d = V(np.sqrt(1 - z * z) * cos(a), z, np.sqrt(1 - z * z) * sin(a))
        if d[2] < -.28 + .55 * max(d[1], 0) and d[1] < .80 or d[1] < -.88: continue
        balls.append((c0 + d * V(.158, .142, .148) * rng.uniform(.90, 1.06), rng.uniform(.030, .040), rng.uniform(0, TAU), rng.choice((-1, 1))))
    def curls(p):
        d = np.full(p.shape[:-1], 9., np.float32)
        for c, r, a, k in balls: q = p - c; l = L(q); m = l < r * 2.2; e = np.where(m, l - r - .0042 * sin(k * np.arctan2(Y(q), X(q) + Z(q) * .3) + a + l * 190), l - r); d = np.minimum(d, e)
        return d * .85
    P["locks"] = Part(curls, c0 - V(.22, .20, .16), c0 + V(.22, .20, .22), .0056, "C_Head", .22)
    return P
def fen(s):
    P = {}; hip, neck, h, arm = sizes(s); w = hip + .040; kit(P, s, w, .034); Coat(P, s, lapels(s, .040, .40, w), w - .01, .550, flare=.014); tails_(P, w, points(4, hip - .64, .20), .55, .80); gloves(P, s, .575, .640)
    # a pole across the shoulders with four lamps on hooks: two of a car, one of a street crossing, one of a house
    top = [(-.66, neck + .060, .225), (-.62, neck + .085, .225), (-.30, neck + .060, .215), (0, neck + .045, .200), (.30, neck + .060, .215), (.62, neck + .085, .225), (.66, neck + .060, .225)]; hooks = [(-.625, neck + .080, .225, .150), (-.375, neck + .064, .218, .170), (.375, neck + .064, .218, .170), (.625, neck + .080, .225, .150)]
    P["yoke"] = Part(lambda p: low(rope(p, top, (.0130, .0130), n=6), *[box(p, (x, neck + .083, .225), (.016, .020, .020), .006) for x in (-.655, .655)], cap(p, (0, neck + .045, .200), (0, hip + .12, .175), .0140, .0120), *[box(p, (0, y, .160), (.075, .018, .018), .008) for y in (neck - .09, hip + .17)]), (-.70, hip + .08, .12), (.70, neck + .14, .26), .0050, "C_UpperChest", .25)
    P["chain"] = Part(lambda p: low(*[both(np.hypot(np.abs(X(p) - x) - .0045 * np.abs(cos(Y(p) * 160)), Z(p) - z) - .0042, y - l + .060 - Y(p), Y(p) - y) for x, y, z, l in hooks]), (-.65, neck - .16, .18), (.65, neck + .11, .26), .0034, "C_UpperChest", .35)
    lamp = [V(x, y - l, z) for x, y, z, l in hooks]; car, street, house = (lamp[0], lamp[3]), lamp[1], lamp[2]; LB = ((-.73, neck - .25, .10), (.73, neck + .06, .33)); lens3 = [(j, street + V(0, (1 - j) * .058, 0)) for j in range(3)]
    P["lamp"] = Part(lambda p: low(*[low(smax(ell(at(p, *c), (0, 0, 0), (.078, .078, .072)), -Z(p) + c[2] - .012, .006), box(at(p, *c), (0, .080, .010), (.012, .014, .012), .005)) for c in car]), *LB, .0050, "C_UpperChest", .25)
    P["rim"] = Part(lambda p: low(*[ring(at(p, *c) + V(0, 0, .012), .076, .0095) for c in car], smax(np.hypot(X(p) - house[0], Z(p) - house[2]) - .030, np.abs(Y(p) - house[1] - .062) - .016, .005), *[both(np.abs(np.hypot(X(p) - house[0], Z(p) - house[2]) - .046) - .004, np.abs(Y(p) - house[1] - y) - .005) for y in (-.03, .01)], *[rope(at(p, *house), [(.026 * cos(a), .055, .026 * sin(a)), (.054 * cos(a), .0, .054 * sin(a)), (.030 * cos(a), -.062, .030 * sin(a)), (0, -.072, 0)], (.0040, .0040)) for a in np.arange(6) * TAU / 6]), *LB, .0042, "C_UpperChest", .3)
    P["glow"] = Part(lambda p: low(*[ell(at(p, *c), (0, 0, -.008), (.070, .070, .034)) for c in car], ell(at(p, *house), (0, -.012, 0), (.036, .044, .036)), cap(at(p, *house), (0, 0, 0), (0, .05, 0), .024, .018)), *LB, .0048, "C_UpperChest", .3)
    P["crossing"] = Part(lambda p: low(box(at(p, *street), (0, 0, 0), (.038, .092, .030), .010), *[both(np.abs(np.hypot(X(p) - c[0], Y(p) - c[1]) - .027) - .0035, np.abs(np.abs(Z(p) - c[2]) - .040) - .014, -.012 - Y(p) + c[1]) for _, c in lens3]), *LB, .0044, "C_UpperChest", .3)
    for j, c in lens3: P["stop" + "abc"[j]] = Part(lambda p, c=c: low(*[ell(at(p, *c), (0, 0, z), (.021, .021, .009)) for z in (-.031, .031)]), c - .06, c + .06, .0036, "C_UpperChest", .4)
    # half-long hair, down to the collar
    P["locks"] = Part(lambda p: low(*[strand(p, [h + V(x * .75, .075, .055 - abs(x) * .3), h + V(x * 1.05, -.01, .100 - abs(x) * .55), h + V(x * 1.25, -.085, .112 - abs(x) * .55), h + V(x * 1.55, -.150 + z, .135 - abs(x) * .45)], (.018, .025, .024, .002), (.012, .014, .012, .002), [(x * 4, .2, 1)] * 2) for x, z in ((-.088, .02), (-.060, .0), (-.030, .015), (.0, -.01), (.030, .01), (.060, -.005), (.088, .02))]), h + V(-.17, -.19, -.02), h + V(.17, .12, .19), .0042, "C_Head", .3)
    return P
def sela(s):
    P = {}; hip, neck, h, arm = sizes(s); w = hip + .035; kit(P, s, w); vest(P, s, lapels(s, -.02, .0, 0), w, .148, .015)
    P["front"] = Part(lambda p: both(np.abs(s.skin(p) - .016) - .0095, np.abs(X(p) - .040 - .16 * clip(Y(p) - neck + .22, 0, .3)) - .0065, w - Y(p), Y(p) - neck, Z(p)), (-.02, w - .02, -.22), (.14, neck + .02, .02), .0038, "body", .35)
    tails_(P, w, lambda th: hip - .36 + .19 * np.abs(th / (TAU / 6) % 1 - .5) * 2 - .12 * clip(np.abs(th) - 1.6, 0, 1), .25, .56, .90); gloves(P, s, .390, .528, "wrap", .0065)
    # the pole she balances with, slung over her back: a small lamp at either end
    a, b = V(-.36, .32, .255), V(.38, neck + .44, .255); u = (b - a) / L(b - a); P["pole"] = Part(lambda p: cap(p, a, b, .0125), a - V(.03, .03, .03), b + V(.03, .03, .03), .0050, "C_UpperChest", .25); P["pole_grip"] = Part(lambda p: low(*[both(cap(p, a, b, .0165) - .002 * sin((p - a) @ u * 260), np.abs((p - a) @ u - L(b - a) * k) - l) for k, l in ((.5, .16), (.13, .025), (.87, .025))]), a - .04, b + .04, .0046, "C_UpperChest", .3)
    ends = [(a, -u), (b, u)]; bud = lambda q, r: np.hypot(X(q), Y(q)) - r * np.sqrt(clip(1 - ((Z(q) - .055) / .062) ** 2, 0, 1)); P["bud"] = Part(lambda p: low(*[both(bud(frame(p, c, d, (0, 0, 1)), .029), np.abs(Z(frame(p, c, d, (0, 0, 1))) - .055) - .055) for c, d in ends]), a - .12, b + .12, .0046, "C_UpperChest", .3)
    P["bud_cage"] = Part(lambda p: low(*[(lambda q: low(both(np.abs(bud(q, .036)) - .0040, (.5 - np.abs(np.arctan2(Y(q), X(q)) / TAU * 5 % 1 - .5)) * .13 - .0050, np.abs(Z(q) - .055) - .060), smax(np.hypot(X(q), Y(q)) - .024, np.abs(Z(q)) - .010, .004), cap(q, (0, 0, .110), (0, 0, .150), .010, .002)))(frame(p, c, d, (0, 0, 1))) for c, d in ends]), a - .15, b + .15, .0042, "C_UpperChest", .3)
    # a coil of steel cable and its hook at her hip
    c = V(-.185, hip - .055, .0); q_ = lambda p: frame(p, c, (-1, .15, .1)); P["coil"] = Part(lambda p: (lambda q: low(*[np.hypot(np.hypot(X(q), Y(q)) - r, Z(q) - z) - .0085 - .0012 * sin(np.arctan2(Y(q), X(q)) * 40 + z * 99) for r, z in ((.070, .0), (.072, .015), (.068, -.015), (.056, .008), (.057, -.008))]))(q_(p)), c - V(.06, .11, .11), c + V(.06, .11, .11), .0044, "C_Hips", .3); P["coil_tie"] = Part(lambda p: (lambda q: low(box(q, (0, .064, 0), (.012, .026, .030), .006), box(q, (0, -.064, 0), (.012, .024, .030), .006)))(q_(p)), c - V(.06, .12, .06), c + V(.06, .12, .06), .0042, "C_Hips", .35)
    return P
def heart(x, y): x = np.abs(x); y = y + .15; return np.minimum(np.hypot(x - .34, y - .30) - .40, both((x + .0) * .76 + (-y - .72) * .65 + 0 * x, y - .30, -y - .72 + 0 * x))
def spade(x, y): return np.minimum(heart(x, -y - .06), both(np.abs(x) - .10 - .30 * clip(-y - .45, 0, 1), np.abs(y + .60) - .30))
def diamond(x, y): return (np.abs(x) * 1.35 + np.abs(y)) * .60 - .48
def club(x, y): return low(np.hypot(x, y - .36) - .34, np.hypot(np.abs(x) - .37, y + .12) - .34, np.hypot(x, y) - .2, both(np.abs(x) - .08 - .30 * clip(-y - .45, 0, 1), np.abs(y + .55) - .32))
def jaz(s):
    P = {}; hip, neck, h, arm = sizes(s); w = hip + .045; kit(P, s, w, .034); Coat(P, s, lapels(s, .046, .40, w), w - .005, .550, flare=.014)
    tails_(P, w, lambda th: hip - .60 + .40 * clip((2.7 - np.abs(th)) / 1.5, 0, 1) + .12 * clip(.30 - np.abs(np.abs(th) - np.pi), 0, 1), 1.0, .74, .95); gloves(P, s, .575, .660)
    # giant cards over the tails: a long row behind, a short one on top
    cards = [(a, d, l, i) for i, (a, d, l) in enumerate([(-2.62, .0, .25), (-1.98, .0, .17), (1.98, .0, .17), (2.62, .0, .25), (np.pi, .018, .10), (-2.30, .018, .035), (2.30, .018, .035), (-1.55, .018, .0), (1.55, .018, .0)])]; CW, CH = .084, .134
    def card(p, a, d, l):                         # across, up and away from one card
        o = V(sin(a) * (.204 + d + .22 * l), w - .110 - l, -.008 - cos(a) * (.186 + d + .26 * l)); q = frame(p, o, (sin(a), .30, -cos(a))); q = turn(q, 2, .10 * np.sign(sin(a)) * min(abs(sin(a)) * 2, 1)); return X(q), Y(q), Z(q) - .010
    CB = ((-.42, hip - .62, -.30), (.42, w + .05, .42)); face = lambda u, v, g=0.: smax(np.abs(u) - CW - g, np.abs(v) - CH - g, .018)
    each = lambda p, f: low(*[f(*card(p, a, d, l), i) for a, d, l, i in cards])
    P["card"] = Part(lambda p: each(p, lambda u, v, z, i: smax(face(u, v), np.abs(z) - .0060, .002)), *CB, .0056, "skirt", .35, hang=w - .10)
    P["card_line"] = Part(lambda p: each(p, lambda u, v, z, i: both(np.abs(face(u, v) + .012) - .0032, np.abs(z) - .0082)), *CB, .0044, "skirt", .3, hang=w - .10)
    def pips(p, red):
        def f(u, v, z, i):
            shape = (heart, spade, diamond, club)[i % 4]; big = shape(u / .046, v / .046) * .046; sm = np.minimum(shape((u + CW - .026) / .013, (v - CH + .030) / .013), shape(-(u - CW + .026) / .013, -(v + CH - .030) / .013)) * .013; return both(np.minimum(big, sm), np.abs(z) - .0086, -9. if (i % 2 == 0) == red else 9.)
        return each(p, f)
    P["pip_red"] = Part(lambda p: pips(p, True), *CB, .0040, "skirt", .25, hang=w - .10); P["pip_black"] = Part(lambda p: pips(p, False), *CB, .0040, "skirt", .25, hang=w - .10)
    # three cards he holds between the fingers of his free hand
    c = V(*s.at["L_Hand"]) + V(-.115, -.030, -.055); fan = [(-.42, 0), (0., 1), (.42, 2)]; one = lambda p, a, i: (lambda q: (X(q), Y(q) - .045, Z(q) + .006 * i))(turn(frame(p, c, (0, 1, .15), (-.4, 0, -1)), 2, a)); HB = (c - V(.13, .05, .14), c + V(.13, .05, .14))
    P["hand_card"] = Part(lambda p: low(*[(lambda u, v, z: smax(smax(np.abs(u) - .030, np.abs(v) - .046, .007), np.abs(z) - .0022, .001))(*one(p, a, i)) for a, i in fan]), *HB, .0030, "L_Hand", .3); P["hand_pip"] = Part(lambda p: low(*[(lambda u, v, z: both((heart, diamond, heart)[i](u / .018, v / .018) * .018, np.abs(z) - .0036))(*one(p, a, i)) for a, i in fan]), *HB, .0026, "L_Hand", .35)
    # a lock of another colour over one eye's side, and a short tail behind
    P["locks"] = Part(lambda p: low(*[strand(p, [h + V(x, .052, .092), h + V(x * 1.2, -.02, .120), h + V(x * 1.5, -.11, .125), h + V(x * 2.2, -.19 - z, .150)], (.012, .019, .016, .002), (.011, .012, .010, .002), [(0, .3, 1)] * 2) for x, z in ((-.020, .0), (.004, .03), (.026, .01))]), h + V(-.10, -.26, .05), h + V(.11, .09, .20), .0040, "C_Head", .3); P["tie"] = Part(lambda p: cap(p, h + V(0, .040, .100), h + V(0, .022, .112), .021, .019) - .002 * sin(Y(p) * 500), h + V(-.05, -.02, .06), h + V(.05, .08, .16), .0036, "C_Head", .4)
    return P
def rixa(s):
    P = {}; hip, neck, h, arm = sizes(s); w = hip + .035; kit(P, s, w, .030); Coat(P, s, lapels(s, .052, .34, 0), w + .070, .480, flare=.012, line=.009); tails_(P, w, points(6, hip - .25, .11), .60, .36, .90); gloves(P, s, .490, .528)
    # the arrow: a lit sign from an old road, bent round her so that it points at her
    way = curve([(-.10, hip + .10, .190), (.16, hip - .02, .230), (.38, hip + .10, .250), (.475, hip + .34, .250), (.505, neck + .17, .240), (.445, neck + .330, .228)], 8); d = np.diff(way, axis=0); d /= L(d)[:, None]; tip, u = way[-1], V(-.88, -.47, -.10); u /= L(u)
    def arrow(p):                                 # across the band, away from its sheet, along it, and the head
        best = np.full(p.shape[:-1], 9., np.float32); across, off, run = best.copy(), best.copy(), best.copy(); l = 0.
        for a, b_ in zip(way, way[1:]):
            ab = b_ - a; m = L(ab); t = clip(((p - a) @ ab) / (m * m), 0, 1); e = p - a - t[..., None] * ab; n = V(0, 0, 1) - (ab[2] / m) * ab / m; n /= L(n); k = L(e); hit = k < best; best = np.where(hit, k, best); across = np.where(hit, np.hypot(e @ np.cross(ab / m, n), e @ ab / m), across); off = np.where(hit, e @ n, off); run = np.where(hit, l + t * m, run); l += m
        q = p - tip; x = q @ u; n = V(0, 0, 1) - u[2] * u; n /= L(n); y = np.abs(q @ np.cross(u, n)); head = both(-x, (y - .100 + x * .43) * .92); return across - .036, off, run, head, q @ n
    AB = ((-.17, hip - .10, .13), (.58, neck + .46, .32)); sheet = lambda p: (lambda a, o, r, h_, z_: (np.minimum(a, h_), np.where(h_ < a, z_, o), r, a, h_))(*arrow(p))
    P["arrow"] = Part(lambda p: (lambda e, z_, *_: smax(e, np.abs(z_) - .014, .005))(*sheet(p)), *AB, .0058, "C_UpperChest", .2); P["arrow_glow"] = Part(lambda p: (lambda e, z_, *_: np.hypot(e + .004, z_ + .015) - .0062)(*sheet(p)), *AB, .0046, "C_UpperChest", .3)
    P["arrow_bulb"] = Part(lambda p: (lambda e, z_, r, a, h_: low(np.sqrt((a + .036) ** 2 + ((r / .052 % 1 - .5) * .052) ** 2 + (z_ + .016) ** 2) - .0125 + 9 * (r < .03), L(p - tip - u * .055 + V(0, 0, .016)) - .0150))(*sheet(p)), *AB, .0044, "C_UpperChest", .3)
    P["frame"] = Part(lambda p: low(cap(p, (-.05, hip + .12, .165), (.40, hip + .22, .275), .0085), cap(p, (-.05, neck - .10, .150), (.43, neck - .02, .275), .0085), cap(p, (0, hip + .10, .150), (0, neck - .06, .140), .0110), box(p, (0, (hip + neck) / 2, .135), (.055, .075, .012), .008)), (-.08, hip + .06, .10), (.46, neck + .02, .30), .0050, "C_UpperChest", .25)
    return P
def bram(s):
    P = {}; hip, neck, h, arm = sizes(s); w = hip + .035; kit(P, s, w); Coat(P, s, lapels(s, .078, .45, w), w - .01, .400, out=.022, flare=.0, line=.013); tails_(P, w, points(5, hip - .38, .10), .62, .56, 1.06); gloves(P, s, .455, .600, "wrap", .0065)
    # the auger: a steel screw that drills for water, and its crank
    a, b = V(-.34, .36, .275), V(.22, neck + .04, .275); u = (b - a) / L(b - a); ln = float(L(b - a)); q = lambda p: frame(p, a, u, (0, 0, 1)); OB = (a - V(.12, .10, .10), b + V(.36, .42, .10))
    P["screw"] = Part(lambda p: (lambda o: (lambda r, g: low(both(np.abs(g) - .0050, r - .078 * clip(Z(o) / .05 + .35, 0, 1), -Z(o), Z(o) - ln * .56), both(r - .0165, -Z(o) - .03, Z(o) - ln * .60), cap(o, (0, 0, .01), (0, 0, -.075), .018, .001)))(np.hypot(X(o), Y(o)), ((Z(o) / .098 - np.arctan2(Y(o), X(o)) / TAU) % 1 - .5) * .098 * .9))(q(p)), *OB, .0050, "C_UpperChest", .3)
    P["screw_edge"] = Part(lambda p: (lambda o: both(np.hypot(np.hypot(X(o), Y(o)) - .078, ((Z(o) / .098 - np.arctan2(Y(o), X(o)) / TAU) % 1 - .5) * .098) - .0068, .035 - Z(o), Z(o) - ln * .56))(q(p)), *OB, .0046, "C_UpperChest", .3)
    P["crank"] = Part(lambda p: rope(p, [a + u * ln * .58, a + u * ln * .86, a + u * ln * .90 + V(.050, -.02, 0), a + u * (ln * .94) + V(.115, -.055, 0), a + u * (ln * .98) + V(.125, -.055, 0), a + u * (ln * 1.10) + V(.115, -.045, 0), a + u * (ln * 1.13) + V(.050, -.01, 0), a + u * ln * 1.15, a + u * ln * 1.24], (.0135, .0135)), *OB, .0050, "C_UpperChest", .3); P["crank_grip"] = Part(lambda p: low(cap(p, a + u * (ln * .985) + V(.124, -.055, 0), a + u * (ln * 1.085) + V(.118, -.048, 0), .0235), L((p - a - u * ln * 1.255) * V(1, 1, 1)) - .038), *OB, .0050, "C_UpperChest", .3)
    strap(P, s, (.13, w + .05), (-.13, neck - .015), .040, .018)
    return P
def lis(s):
    P = {}; hip, neck, h, arm = sizes(s); w = hip + .035; kit(P, s, w, .032, cowl=False); Coat(P, s, lapels(s, .010, .25, w), w - .02, .480, flare=.014, line=.011); tails_(P, w, lambda th: points(5, hip - .56, .16)(th) + .16 * clip(1.8 - np.abs(th), 0, 1), .38, .70, .96, 5); gloves(P, s, .490, .528)
    # the scarf: three bands of light, wound round the neck, with two long ends that float behind her
    n0 = V(0, neck + .010, .006); k_ = lambda p: np.hypot((np.hypot(X(p) / 1.03, Z(p) - n0[2]) - .076) * 1.0, (Y(p) - n0[1] - .12 * (Z(p) - n0[2])) * .72); P["wrap"] = Part(lambda p: low(smin(k_(p) - .026 - .0035 * sin(around(p) * 6 + Y(p) * 80), L(at(p, .045, neck - .008, .088)) - .026, .02)), (-.15, neck - .07, -.14), (.15, neck + .09, .15), .0048, "C_UpperChest")
    ends = [[(.045, neck - .010, .095), (.11, neck + .045, .170), (.22, neck + .040, .250), (.33, neck - .070, .310), (.40, neck - .230, .350), (.52, neck - .330, .400), (.60, neck - .480, .430)], [(.040, neck - .015, .095), (.02, neck - .010, .190), (-.09, neck - .070, .270), (-.17, neck - .210, .320), (-.16, neck - .380, .360), (-.27, neck - .510, .410), (-.36, neck - .660, .430)]]; look = [(0, .8, .6), (.1, .6, 1), (.2, .5, 1), (.3, .3, 1), (.2, .4, 1), (.2, .3, 1), (.2, .2, 1)]; wide = (.020, .046, .060, .066, .066, .058, .010); EB = ((-.42, neck - .70, .05), (.66, neck + .12, .49))
    def bands(p, k):
        d = np.full(p.shape[:-1], 9., np.float32)
        for e in ends:
            q = curve(e, 6); t = np.linspace(0, 1, len(q)); W = np.interp(t, np.linspace(0, 1, 7), wide); F = np.stack([np.interp(t, np.linspace(0, 1, 7), [f_[i] for f_ in look]) for i in range(3)], 1); far = np.full(p.shape[:-1], 9., np.float32); mark = far.copy()
            for i in range(len(q) - 1): a, ab = q[i], q[i + 1] - q[i]; l = L(ab); r = clip(((p - a) @ ab) / (l * l), 0, 1); v = p - a - r[..., None] * ab; u = ab / l; m = F[i] - (F[i] @ u) * u; m = (m / L(m)).astype(np.float32); o = L(v); g = v @ np.cross(u, m); half = W[i] + (W[i + 1] - W[i]) * r; c = g / half + .16 * np.sin((t[i] + r / len(q)) * 21); b = both(np.abs(g) - half, {0: c + .30, 1: np.abs(c - .02) - .34, 2: .34 - c}[k] * half, np.abs(v @ m) - .0048, np.abs(v @ u) - .004); hit = o < far; mark = np.where(hit, b, mark); far = np.minimum(far, o)
            d = np.minimum(d, mark)
        return d
    for k in range(3): P[f"aurora{'abc'[k]}"] = Part(lambda p, k=k: bands(p, k), *EB, .0056, "C_UpperChest", .28)
    # a jar with a piece of light in it
    c = V(.195, hip - .055, -.010); P["jar"] = Part(lambda p: (lambda o: low(both(np.abs(cyl(o, -.050, .040, .040, .012)) - .0022, Y(o) - .040)))(at(p, *c)), c - .07, c + .07, .0040, "C_Hips", .3); P["jar_light"] = Part(lambda p: (lambda o: ell(o, (0, -.006, 0), (.026, .038, .026)))(at(p, *c)), c - .05, c + .05, .0044, "C_Hips", .3); P["jar_lid"] = Part(lambda p: (lambda o: low(cyl(o, .036, .058, .043, .005), rope(o, [(-.036, .05, 0), (-.030, .090, 0), (.0, .105, 0), (.030, .090, 0), (.036, .05, 0)], (.0045, .0045))))(at(p, *c)), c - V(.07, .0, .07), c + V(.07, .13, .07), .0040, "C_Hips", .35)
    # a long plait over the shoulder
    way = curve([h + V(.055, -.020, .060), h + V(.105, -.070, .020), h + V(.115, -.130, -.090), h + V(.098, -.210, -.158), h + V(.088, -.320, -.172)], 7); t = np.linspace(0, 1, len(way))
    def plait(p):
        d = np.full(p.shape[:-1], 9., np.float32)
        for i in range(len(way) - 1):
            x = (1 if i % 2 else -1) * .009; g = way[min(i + 1, len(way) - 1)] - way[i]; g /= L(g); side = np.cross(g, V(0, 0, 1)); side /= L(side); c_ = way[i] + side * x; r = .0215 * (1 - .28 * t[i]); q = p - c_; tw = (g * .75 - side * np.sign(x) * .66); al = q @ tw; d = smin(d, np.sqrt(np.maximum((q * q).sum(-1) - al * al, 0) + (al * .62) ** 2) - r * .82, .003)
        return smin(d, cap(p, way[-1], way[-1] + V(-.004, -.055, -.004), .0135, .002), .006)
    P["locks"] = Part(plait, np.min(way, 0) - V(.05, .08, .05), np.max(way, 0) + .05, .0038, lambda v: {"C_Head": clip((v[:, 1] - neck + .02) / .10, 0, 1), "C_UpperChest": 1 - clip((v[:, 1] - neck + .02) / .10, 0, 1)}, .3); P["tie"] = Part(lambda p: cap(p, way[-1] + V(0, .008, 0), way[-1] - V(0, .008, 0), .0190), way[-1] - .04, way[-1] + .04, .0034, "C_UpperChest", .4)
    return P
# ---- bodies ------------------------------------------------------------------------------------------
off = ("Tops", "Bottoms", "Shoes", "AccessoryNeck", "Accessory")
def bare(y, x=9., x1=9., hair=None):
    """Keeps the body above y, except the arms between x and x1, which sleeves cover."""
    return rule(off, hair, lambda c: (c[:, 1] > y) & ~((np.abs(c[:, 0]) > x) & (np.abs(c[:, 0]) < x1)))
catless = lambda name, c: none(c) if name.endswith("HAIR_02") or c[:, 1].max() > 1.6503 else anything(c)      # that sample wears cat ears
CAST = {      # name: sample, skin picture from, shapes, what to keep of the body, iris colours
    "cael": ("HairSample_Male", "HairSample_Male", cael, bare(.32), ((66, 30, 6), (255, 190, 80))),
    "luma": ("Darkness_Shibu", "HairSample_Female", luma, bare(.32, .19, .46), ((90, 34, 6), (255, 170, 60))),
    "fen": ("Sakurada_Fumiriya", "HairSample_Male", fen, bare(.32, .20, .53), ((8, 60, 50), (120, 240, 190))),
    "sela": ("Sendagaya_Shino", "Sendagaya_Shino", sela, bare(.32), ((20, 40, 110), (140, 190, 255))),
    "jaz": ("HairSample_Male", "HairSample_Male", jaz, bare(.32, .20, .53), ((60, 20, 100), (200, 150, 255))),
    "rixa": ("HairSample_Female", "HairSample_Female", rixa, bare(.32, .19, .46, catless), ((10, 70, 110), (120, 235, 255))),
    "bram": ("Sakurada_Fumiriya", "HairSample_Male", bram, bare(.32, .20, .38), ((20, 60, 100), (170, 220, 255))),
    "lis": ("Sendagaya_Shibu", "Sendagaya_Shibu", lis, bare(.32, .19, .46), ((50, 30, 110), (190, 160, 255)))}
if __name__ == "__main__":
    folder = pathlib.Path(sys.argv[1]); T.CAST.update({n: (*c, off) for n, c in CAST.items()}); T.main(folder, sys.argv[2:] or list(CAST))

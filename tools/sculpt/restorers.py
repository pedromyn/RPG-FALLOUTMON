"""The Restorers, the faction that wants the old world back: three soldiers in spotless white and their general.

The owner chose on 24 December 2026: a white, immaculate army; the general is an elegant older lady in white, who wears mementos of
her children; only the elite covers the face; machines of shapes that never were fight beside them. Names, the mark (a doorway
with a light in it), the blue light and the weapons are Claude's picks, open to change.

res_common    the common one: a buttoned white coat, half a cape with the mark, a lance of light on the back
res_engineer  the specialist: commands the machines; carries them asleep in a rack on her back, one is awake on her shoulder
res_elite     the elite: plates like porcelain, a helmet without a face, four doors on the back
res_general   the leader: the only colours in the whole army are the things her children left

Usage: python tools/sculpt/restorers.py <folder with the samples> [names]. Needs what trainers.py needs.
Colours are in godot/showcase/restorers.gd.
"""
import trainers as T
from trainers import *
from act2_trainers import sizes, off
from anime_hair import TAU, Locks, falls, hair_picture, look
from wild_raiders import Coat, belt_, boots, slacks, stand, strand
from ascendants import surf, face_paint

FOLDER = pathlib.Path(sys.argv[1]) if len(sys.argv) > 1 else None
import ascendants; ascendants.FOLDER = FOLDER

# ---- what they share -----------------------------------------------------------------------------------
def arch(x, y, r):
    """The distance to the outline of a doorway, r half as wide as it."""
    return np.where(y > 0, np.hypot(x, y) - r, np.maximum(np.abs(x) - r, -1.35 * r - y))
def mark(x, y, r):
    """Their mark: a doorway inside a doorway, and a light in it."""
    return low(np.abs(arch(x, y, r)) - .085 * r, np.abs(arch(x, y + .16 * r, .62 * r)) - .05 * r), np.hypot(x, y + .22 * r) - .20 * r
def front_panel(P, s, w, top, half, spread, out=.026):
    """The buttoned front of the coat, wider towards the chest, with an edge and two rows of buttons."""
    wide = lambda y: half + spread * clip((y - w) / (top - w), 0, 1) ** 1.3; e = lambda p: both(np.abs(X(p)) - wide(Y(p)), w - Y(p), Y(p) - top); B = ((-half - spread - .03, w - .03, -.27), (half + spread + .03, top + .03, 0)); f = lambda p: np.where(Z(p) < 0, s.skin(p) - out, 9.)
    P["panel"] = Part(lambda p: smax(np.abs(f(p)) - .0060, e(p), .004), *B, .0050, "body"); P["panel_line"] = Part(lambda p: both(np.abs(f(p)) - .0088, np.abs(e(p) + .004) - .0036), *B, .0040, "body", .3)
    spots = [surf(s, x * (wide(y) - .024), y, out + .006) for x in (-1, 1) for y in np.linspace(w + .035, top - .045, 5)]; P["button"] = Part(lambda p: low(*[ell(p, c, (.0105, .0105, .0075)) for c in spots]), *B, .0032, "body", .4)
def cuffs(P, s, x0, x1, out=.030):
    """Turned-back cuffs, wider towards the elbow, with a line of light."""
    a = s.at["R_LowerArm"][1]; X_ = lambda p: np.abs(X(p)); o = lambda p: out + .10 * clip(x1 - X_(p), 0, .1); B = ((-x1 - .03, a - .13, -.13), (x1 + .03, a + .13, .13)); e = lambda p: both(x0 - X_(p), X_(p) - x1)
    P["cuff"] = Part(lambda p: smax(np.abs(s.skin(p) - o(p)) - .0062, e(p), .004), *B, .0050, "body"); P["cuff_line"] = Part(lambda p: both(np.abs(s.skin(p) - o(p)) - .0088, np.abs(e(p) + .005) - .0040), *B, .0040, "body", .3); P["cuff_light"] = Part(lambda p: both(np.abs(s.skin(p) - o(p)) - .0084, np.abs(X_(p) - (x0 + x1) / 2) - .0036), *B, .0038, "body", .35)
def shoulder(P, s, sides, grow=1., name="pauldron"):
    """One smooth plate over the shoulder, like porcelain, with a second one beneath it."""
    a, arm = s.at["R_UpperArm"][0], s.at["R_LowerArm"][1]; over = lambda p: np.abs(np.arctan2(Z(p) - .004, Y(p) - arm + .03))
    def one(p, k, line=False): x = np.abs(X(p)) - a + .020 - .070 * k * grow; g = over(p); e = both(-x, x - (.092 - .020 * k) * grow + .020 * g ** 2, (g - 1.75 + .25 * k) * .07, arm - .012 - .030 * k - Y(p) - .25 * clip(x, 0, .1)); return both(np.abs(s.skin(p) - .050 + .014 * k) - (.0092 if line else .0064), np.abs(e + .005) - .0038 if line else e, 18. * (X(p) * sides < 0) - 9. if sides else -9.)
    B = ((-a - .22 * grow, arm - .13, -.18), (a + .22 * grow, arm + .19, .18)); P[name] = Part(lambda p: low(one(p, 0), one(p, 1)), *B, .0050, "body", .25); P[name + "_line"] = Part(lambda p: low(one(p, 0, True), one(p, 1, True)), *B, .0042, "body", .3)
def skirts(P, w, hem, start, deep, f=1., folds=6, wide=1.):
    """The tails of the coat, and their lining."""
    prof = [(w, .172 * f, .150 * f), (w - .10, .196 * f, .176 * f), (w - .32, .226 * f * wide, .222 * f * wide), (w - .80, .275 * f * wide, .295 * f * wide)]; B = ((-.38, w - deep, -.38), (.38, w + .02, .39)); coat_tails(P, "tail", w, prof, hem, start, *B, line=.008, folds=folds, deep=.035)
    P["lining"] = Part(lambda p: (lambda g: both(np.abs(g[1] + .0095) * .9 - .0040, g[3] + .010, Y(p) - w + .02))(tails(p, w, prof, hem, start, folds=folds, deep=.035)), *B, .0062, "skirt", .25, hang=w - .12)
class Cape:
    """Cloth from the shoulders down the back. side: 0 both shoulders, else only that one."""
    def __init__(self, P, s, y0, half, spread, out=.150, back=.10, folds=30., deep=.013, side=0, hem=0., name="cape", line=True, sway=True):
        hip, neck, h, arm = sizes(s); y1 = arm + .035; k = lambda p: clip((y1 - Y(p)) / (y1 - y0), -.2, 1.05); q0 = side * .075
        self.z = z = lambda p: out - .062 * clip((Y(p) - y1 + .17) / .17, 0, 1.2) ** 1.6 + back * np.maximum(k(p), 0) ** 1.2 + deep * clip(k(p) * 2.2, 0, 1) * sin((X(p) - q0) * folds) - .55 * (X(p) - q0) ** 2; end = lambda p: y0 + hem * np.abs(X(p) - q0) + .008 * sin((X(p) - q0) * folds + .8); e = lambda p: both(np.abs(X(p) - q0) - half - spread * clip(k(p), 0, 1) ** .8, end(p) - Y(p), Y(p) - y1 - .012 + 2.6 * np.maximum(np.abs(X(p) - q0) - half + .075, 0) ** 1.35)
        sheet = lambda p: smax(np.abs(Z(p) - z(p)) * .82 - .0058, e(p), .004); reach_ = s.at["R_UpperArm"][0] + .012; lap = lambda p: smax(np.abs(s.skin(p) - .030) - .0062, both(np.abs(X(p)) - reach_, Y(p) - neck - .015 - 9 * (np.abs(X(p)) > .12), arm - .055 - Y(p) + .4 * clip(.03 - Z(p), 0, .1), -.050 - Z(p), 18. * (X(p) * side < -.02) - 9. if side else -9.), .004)
        w = half + spread + .05; self.B = ((q0 - w - .04, y0 - .04, -.10), (q0 + w + .04, neck + .09, out + back + .07)); on = lambda v: (lambda t: {"C_UpperChest": 1 - t * .5, "C_Hips": t * .5})(clip((hip + .1 - v[:, 1]) / .3, 0, 1)); self.on, self.e, self.hang = on, e, y1 - .20
        P[name] = Part(lambda p: smin(sheet(p), lap(p), .030), *self.B, .0062, on, .22, hang=self.hang)
        P[name + "_in"] = Part(lambda p: both(np.abs(Z(p) - z(p) + .0100) * .82 - .0038, e(p) + .008, Y(p) - arm + .19), *self.B, .0064, on, .22, hang=self.hang)
        if line: P[name + "_line"] = Part(lambda p: both(np.abs(Z(p) - z(p)) * .82 - .0086, np.abs(e(p) + .020) - .0042, Y(p) - arm), *self.B, .0050, on, .28, hang=self.hang)
    def sign(self, P, x, y, r, name="sign"):
        B = (V(x - r - .03, y - 1.35 * r - .03, .05), V(x + r + .03, y + r + .03, .36)); flat = lambda p: np.where(Z(p) > self.z(p), (Z(p) - self.z(p)) * .82 - .0092, .003); P[name] = Part(lambda p: both(flat(p), mark(X(p) - x, Y(p) - y, r)[0]), *B, .0040, self.on, .3, hang=self.hang); P[name + "_light"] = Part(lambda p: both(flat(p) - .001, mark(X(p) - x, Y(p) - y, r)[1]), *B, .0040, self.on, .35, hang=self.hang)
def clasp(P, s, y=None):
    """The mark in metal at the throat."""
    neck = s.at["C_Neck"][1]; y = neck - .030 if y is None else y; c = surf(s, 0, y, .040); r = .021; B = (c - .05, c + .05); P["clasp"] = Part(lambda p: (lambda q: both(np.abs(Z(q)) - .0065, low(mark(X(q), Y(q), r)[0], arch(X(q), Y(q), r) + 9. * (Z(q) < -.002))))(at(p, *c)), *B, .0030, "C_UpperChest", .4); P["clasp_light"] = Part(lambda p: ell(at(p, *c), (0, -.004, -.006), (.0065, .0065, .006)), *B, .0026, "C_UpperChest", .4)
hair = lambda P, H, h: P.update(hair=T.Ready(H.mesh(), falls(h)))
bald = lambda name, c: none(c)
def keep(x, y=.36, hair=None): return rule(off, hair, lambda c: (np.abs(c[:, 0]) > x) | (c[:, 1] > y))      # hands, neck and head stay

# ---- the common one ------------------------------------------------------------------------------------
def common(s):
    P = {}; hip, neck, h, arm = sizes(s); w = hip + .030
    Coat(P, s, lambda p: 0 * Y(p) - 1., w - .010, .560, out=.016, flare=.010); front_panel(P, s, w, neck - .055, .050, .062); stand(P, s, open_=.10, y1=.052, r=.076, flare=.22); P["collar_line"] = Part(lambda p: both(P["collar"].f(p) - .0025, np.abs(Y(p) - neck - .036 + .30 * clip(-Z(p), 0, .1)) - .0045), P["collar"].lo, P["collar"].hi, .0040, "C_Neck", .3)
    belt_(P, s, w - .002, .019, .030); c = surf(s, 0, w - .002, .036); P["buckle"] = Part(lambda p: smax(arch(X(p) - c[0], Y(p) - c[1] - .003, .021), np.abs(Z(p) - c[2]) - .008, .002), c - .05, c + .05, .0032, "C_Hips", .4)
    skirts(P, w, lambda th: hip - .52 + .13 * clip(1 - np.abs(th) / 1.6, 0, 1), .30, .72); slacks(P, s, .43, .010, .004); boots(P, s, lambda p: .47 + .035 * cos(np.arctan2(X(p) - .055, -Z(p) + .01)), lambda p: both(np.abs(s.leg(p) - .027) - .0080, np.abs(Y(p) - .458 - .035 * cos(np.arctan2(X(p) - .055, -Z(p) + .01))) - .008))
    cuffs(P, s, .470, .572); shoulder(P, s, 1)
    C = Cape(P, s, hip - .10, .150, .065, side=-1, folds=34.); C.sign(P, -.085, hip + .21, .062)
    # the lance: a white staff in three pieces, a blade of light folded into its head
    a, b = V(.200, hip - .30, .255), V(.085, neck + .36, .205); u = (b - a) / L(b - a); t = lambda p: (p - a) @ u; r = lambda p: L(p - a - t(p)[..., None] * u); l = float(L(b - a)); B = (np.minimum(a, b) - .09, np.maximum(a, b) + .09); q = lambda p: frame(p, a, u, (0, 0, 1))
    P["lance"] = Part(lambda p: low(both(r(p) - .0125, -t(p), t(p) - l * .78), both(r(p) - .024 + .20 * clip(t(p) - l * .70, 0, .06), l * .60 - t(p), t(p) - l * .76)), *B, .0042, "C_UpperChest", .3); P["lance_ring"] = Part(lambda p: low(*[both(np.abs(r(p) - k) - .0045, np.abs(t(p) - l * f) - .009) for f, k in ((.02, .014), (.30, .014), (.45, .014), (.61, .024))]), *B, .0036, "C_UpperChest", .3)
    P["lance_head"] = Part(lambda p: (lambda q: both(np.maximum(np.abs(X(q)) - .034 * clip((l - Z(q)) / (l * .24), 0, 1) ** .7, l * .72 - Z(q)), -(np.abs(X(q)) - .011 * clip((l * .96 - Z(q)) / (l * .16), 0, 1)), np.abs(Y(q)) - .0075))(q(p)), *B, .0036, "C_UpperChest", .3); P["lance_light"] = Part(lambda p: (lambda q: both(np.abs(X(q)) - .009 * clip((l * .95 - Z(q)) / (l * .16), 0, 1), l * .765 - Z(q), np.abs(Y(q)) - .0060))(q(p)), *B, .0032, "C_UpperChest", .35)
    clasp(P, s)
    # fair hair, parted at the side and tied at the nape
    H = Locks(h, 11); H.cap((44, 40, 26, 0, -16, -30, -36)); wob = H.wob; knot = V(0, -.075, .098); part = lambda z, x=0.: V(-.30 + x, .93, z)
    for lift, N in ((.012, 17), (.021, 14)):
        for phi in np.linspace(84, 276, N) + wob(3): r_ = np.radians(phi); x, z = np.sin(r_), -np.cos(r_); dx = V(x * .016, 0, 0); H.lock(part(.05 + .4 * H.R.random()), phi, -4 - 8 * (z > .3), [(x * (.088 + lift * .6), -.045, .030 + z * (.076 + lift * .5)), knot + dx + V(x * .030, .014, -.012), knot + dx + V(0, -.012, .006)], .0235, lift, 26)
    for k in range(11): x = (k - 5) / 5; ln = .30 - .07 * abs(x) + wob(.03); H.lock(knot, 180, -40, [knot, knot + V(x * .014, -.004, .034), knot + V(x * .034, -.070, .058 + wob(.008)), knot + V(x * .040 + wob(.01), -.05 - ln * .5, .056), knot + V(x * .034 + wob(.02), -.03 - ln, .064 + wob(.012))], .0165, .006, 26, .97)
    for s_, rows in ((-1, ((18, .040, .044, -.128, .0125), (34, .010, .078, -.118, .0155), (50, -.030, .102, -.092, .0165), (66, -.065, .112, -.060, .0160))), (1, ((8, .058, .030, -.134, .0140), (22, .034, .068, -.128, .0175), (37, .002, .098, -.110, .0185), (52, -.036, .116, -.080, .0180), (67, -.070, .118, -.050, .0165)))):
        for phi, y, x, z, w_ in rows: H.lock(part(-.50, .05 * s_), s_ * phi, 38, [(s_ * x * .80, (.080 + y) * .5 + .012, z - .012), (s_ * x * 1.04, y + .004, z - .004), (s_ * (x * 1.08 + .008), y - .024, z + .010)], w_, .026 if s_ < 0 else .034, 24)
    hair(P, H, h); hair_picture(OUT / "asc_hair.png"); kn = h + V(0, .090, 0) + knot; P["tie"] = Part(lambda p: (lambda q: both(np.abs(np.hypot(X(q), Y(q)) - .021) - .0062, np.abs(Z(q)) - .011))(frame(p, kn + V(0, -.004, .016), (0, -.35, 1))), kn - .06, kn + .07, .0032, "C_Head", .4); return P

# ---- the specialist ------------------------------------------------------------------------------------
def egg(p, c, r):
    """A machine asleep: a white ball of two halves; the distance to it and to the line of light between them."""
    q = at(p, *c); d = L(q) - r; return smax(d, .10 * r - np.abs(Y(q)), .003), both(np.abs(d + .10 * r) - .06 * r, np.abs(Y(q)) - .13 * r)
def crawler(c, r, legs=6):
    """A machine awake: the halves have come apart round its core, and thin legs carry it. Returns shell, core, joints."""
    c = V(*c); L_ = [(lambda a: [c + V(cos(a), 0, sin(a)) * r * .45, c + V(cos(a) * r * 1.65, r * .85, sin(a) * r * 1.65), c + V(cos(a) * r * 1.95, -r * .25, sin(a) * r * 1.95), c + V(cos(a) * r * 1.75, -r * 1.35, sin(a) * r * 1.75)])(k * TAU / legs + .3) for k in range(legs)]
    white = lambda p: (lambda q: low(both(L(at(q, 0, r * .16, 0)) - r, r * .30 - Y(q)), both(L(at(q, 0, -r * .16, 0)) - r, r * .30 + Y(q)), *[low(cap(p, a[1], a[2], r * .085, r * .10), cap(p, a[2], a[3], r * .11, .0010)) for a in L_]))(at(p, *c)); steel = lambda p: low(*[low(cap(p, a[0], a[1], r * .06, r * .06), L(p - a[1]) - r * .15, L(p - a[2]) - r * .13) for a in L_]); core = lambda p: low(L(p - c) - r * .50, both(np.abs(np.hypot(X(p) - c[0], Z(p) - c[2]) - r * .80) - r * .05, np.abs(Y(p) - c[1]) - r * .06))
    return white, core, steel, (c - r * 2.2, c + r * 2.2)
def engineer(s):
    P = {}; hip, neck, h, arm = sizes(s); w = hip + .045
    Coat(P, s, lambda p: 0 * Y(p) - 1., w - .010, .400, out=.015, flare=.0); front_panel(P, s, w, neck - .050, .034, .050); stand(P, s, open_=.10, y1=.040, r=.066, flare=.22); P["collar_line"] = Part(lambda p: both(P["collar"].f(p) - .0025, np.abs(Y(p) - neck - .026 + .30 * clip(-Z(p), 0, .1)) - .0045), P["collar"].lo, P["collar"].hi, .0040, "C_Neck", .3)
    belt_(P, s, w, .017, .028); c = surf(s, 0, w, .034); P["buckle"] = Part(lambda p: smax(arch(X(p) - c[0], Y(p) - c[1] - .003, .019), np.abs(Z(p) - c[2]) - .008, .002), c - .05, c + .05, .0032, "C_Hips", .4)
    skirts(P, w, lambda th: hip - .30 - .20 * clip((np.abs(th) - .7) / 2.0, 0, 1) + .05 * np.abs(sin(th * 2.5)), .34, .66, .92, 6, 1.12); slacks(P, s, .28, .008, .003); boots(P, s, lambda p: .43 + .030 * cos(np.arctan2(X(p) - .055, -Z(p) + .01)), lambda p: both(np.abs(s.leg(p) - .026) - .0078, np.abs(Y(p) - .420 - .030 * cos(np.arctan2(X(p) - .055, -Z(p) + .01))) - .007))
    # the gauntlets she conducts with: white shells, three rings of light, a small dial
    a = s.at["R_LowerArm"][1]; X_ = lambda p: np.abs(X(p)); B = ((-.54, a - .13, -.13), (.54, a + .13, .13)); o = lambda p: .024 + .014 * sin(clip((X_(p) - .365) / .15, 0, 1) * np.pi); ringy = lambda p: np.abs(((X_(p) - .392) / .043) % 1 - .5) * .043
    P["gauntlet"] = Part(lambda p: smax(np.abs(s.skin(p) - o(p)) - .0085, both(.360 - X_(p), X_(p) - .515, .0052 - ringy(p) - 9. * (np.abs(X_(p) - .435) > .062)), .003), *B, .0044, "body", .28); P["gauntlet_light"] = Part(lambda p: both(np.abs(s.skin(p) - o(p) + .003) - .0070, np.abs(X_(p) - .435) - .062, ringy(p) - .0050), *B, .0040, "body", .3)
    shoulder(P, s, 0, .82)
    # the rack: six of them asleep in a white frame shaped like the mark
    z0 = .205; y0 = hip + .30; r = .056; cells = [V(x, y0 + y, z0) for x, y in ((-.070, -.215), (.070, -.215), (-.070, -.085), (.070, -.085), (-.070, .045), (.070, .045))]; RB = (V(-.20, y0 - .33, .07), V(.20, y0 + .24, .30)); out_ = lambda p: np.where(Y(p) - y0 > .010, np.hypot(X(p), Y(p) - y0 - .010) - .170, np.maximum(np.abs(X(p)) - .170, y0 - .295 - Y(p)))
    P["rack"] = Part(lambda p: low(smax(both(np.abs(out_(p)) - .0100, np.abs(Z(p) - z0) - .030), -9., .003), both(out_(p), np.abs(Z(p) - z0 + .034) - .0075), box(p, (0, y0 + .06, .130), (.060, .070, .040), .012)), *RB, .0056, "C_UpperChest", .22); P["rack_line"] = Part(lambda p: both(np.abs(out_(p)) - .0125, np.abs(np.abs(Z(p) - z0) - .024) - .0042), *RB, .0044, "C_UpperChest", .3)
    P["eggs"] = Part(lambda p: low(*[egg(p, c_, r)[0] for c_ in cells]), *RB, .0050, "C_UpperChest", .25); P["egg_light"] = Part(lambda p: low(*[egg(p, c_, r)[1] for c_ in cells]), *RB, .0042, "C_UpperChest", .3)
    strap_ = lambda p: both(np.abs(s.skin(p) - .032) - .0055, np.abs(np.abs(X(p)) - .088 + .12 * clip(neck - .10 - Y(p), 0, .2)) - .011, w + .010 - Y(p), Y(p) - neck - .03); P["harness"] = Part(strap_, (-.14, hip + .01, -.24), (.14, neck + .06, .20), .0046, "body", .3)
    # one is awake, on her shoulder
    white, core, steel, CB = crawler((-.150, neck + .058, .010), .042); P["bot"] = Part(white, *CB, .0030, "C_UpperChest", .35); P["bot_core"] = Part(core, *CB, .0032, "C_UpperChest", .35); P["bot_joint"] = Part(steel, *CB, .0028, "C_UpperChest", .4)
    # an eyepiece on a thin arm, from a pod at the ear
    e = h + V(.040, .060, -.128); ear = h + V(.112, .060, .006); EB = (h + V(-.02, -.03, -.17), h + V(.16, .14, .06)); n = V(.22, 0, -.97); f = lambda p: frame(p, e, n)
    P["lens"] = Part(lambda p: low(both(np.abs(np.hypot(X(f(p)), Y(f(p))) - .027) - .0032, np.abs(Z(f(p))) - .0045), rope(p, [e + V(.026, .004, .004), h + V(.098, .066, -.100), h + V(.118, .064, -.050), ear], (.0032, .0040)), disc(at(p, *ear), .026, .013, 0, .005)), *EB, .0030, "C_Head", .35); P["lens_light"] = Part(lambda p: low(both(np.abs(np.hypot(X(f(p)), Y(f(p))) - .0225) - .0016, np.abs(Z(f(p))) - .0030), both(np.abs(np.hypot(Y(p) - ear[1], Z(p) - ear[2]) - .013) - .0030, np.abs(X(p) - ear[0] - .012) - .0035)), *EB, .0024, "C_Head", .4)
    clasp(P, s); return P

# ---- the elite ----------------------------------------------------------------------------------------
def elite(s):
    P = {}; hip, neck, h, arm = sizes(s); w = hip + .030; ax = lambda p: np.abs(X(p))
    P["under"] = Part(lambda p: smax(np.abs(s.skin(p) - .009) - .0055, both(w - .06 - Y(p), Y(p) - neck - .055 - 9 * (ax(p) > .13), ax(p) - .600), .004), (-.63, w - .09, -.22), (.63, neck + .08, .20), .0060, "body"); slacks(P, s, .28, .009, .006)
    # plates with thin gaps between them. seam() is the distance to the nearest gap
    chest = neck - .235; mid = lambda p: np.abs(X(p)) * .28
    def seam(p): y, x = Y(p), ax(p); t = x < .165; return np.where(t, low(np.abs(y - chest + mid(p)), np.abs(y - chest + .072 + mid(p) * .8), np.abs(y - chest + .140 + mid(p) * .6), np.where((y > chest - mid(p)) & (Z(p) < 0), np.abs(x), 9.), np.abs(x - .163)), low(np.abs(x - .163), np.abs(x - .355), np.abs(x - .390)))
    bulge = lambda p: .022 + .009 * clip(seam(p) / .05, 0, 1) ** .6 + .012 * (ax(p) < .165) * clip((Y(p) - chest) / .08, 0, 1) * (Z(p) < 0); edge = lambda p: both(w + .012 - Y(p), Y(p) - neck + .012 - 9 * (ax(p) > .16), ax(p) - .585)
    PB = ((-.62, w - .02, -.27), (.62, neck + .06, .24)); P["plates"] = Part(lambda p: smax(np.abs(s.skin(p) - bulge(p)) - .0070, both(edge(p), .0050 - seam(p)), .003), *PB, .0052, "body", .28)
    P["plates_light"] = Part(lambda p: both(np.abs(s.skin(p) - .019) - .0060, edge(p), low(both(np.abs(Y(p) - chest + mid(p)) - .0046, ax(p) - .150), both(ax(p) - .0046, chest - Y(p), Y(p) - neck + .05, Z(p)), np.abs(ax(p) - .3725) - .012)), *PB, .0044, "body", .3)
    shoulder(P, s, 0, 1.28)
    # legs: thigh, knee, shin
    cuts = (.655, .545); leg = lambda p: low(*[np.abs(Y(p) - c - .05 * np.abs(X(p) - .055)) for c in cuts]); pair(P, "legplate", lambda p: smax(np.abs(s.leg(p) - .024 - .014 * clip(leg(p) / .06, 0, 1) ** .6 - .010 * ((Y(p) > .545) & (Y(p) < .655) & (Z(p) < 0))) - .0072, both(.105 - Y(p), Y(p) - .860 + .25 * clip(X(p) - .05, -.1, .1), .0050 - leg(p)), .003), *LEG(.09, .90), .0056, .28)
    pair(P, "leg_light", lambda p: both(np.abs(s.leg(p) - .017) - .0055, leg(p) - .0060), *LEG(.50, .70), .0044, .3); boots(P, s, lambda p: .30 + 0 * Y(p))
    # the skirt: stiff panels, each with a line
    n = 7; prof = [(w + .01, .180, .158), (w - .16, .220, .200), (w - .50, .262, .262), (w - .75, .285, .290)]; ys = [a[0] for a in prof][::-1]
    def pan(p): y = Y(p); th = around(p, -.008); g = ((th / TAU * n) % 1 - .5); rx, rz = (np.interp(y, ys, [a[i] for a in prof][::-1]) for i in (1, 2)); e, _ = ering(p, 0, rx, rz, -.008); r_ = np.hypot(X(p), Z(p)); a = np.abs(g) * TAU / n * r_; wide = np.pi / n * r_ - .007; l = np.interp(np.abs(th), (0, .44, .46, 1.34, 1.36, 2.24, 2.26, 3.2), (.40, .40, .50, .50, .62, .62, .72, .72)); return e.astype(np.float32), both(a - wide, y - w - .010, w - l - y + .35 * a).astype(np.float32), a
    KB = ((-.36, w - .77, -.36), (.36, w + .04, .36)); P["panelskirt"] = Part(lambda p: (lambda g: smax(np.abs(g[0]) * .9 - .0075, g[1], .003))(pan(p)), *KB, .0058, "skirt", .22); P["panelskirt_line"] = Part(lambda p: (lambda g: both(np.abs(g[0]) * .9 - .0100, np.abs(g[1] + .014) - .0038))(pan(p)), *KB, .0046, "skirt", .3)
    belt_(P, s, w + .006, .017, .040); c = surf(s, 0, w + .006, .048); P["buckle"] = Part(lambda p: smax(arch(X(p) - c[0], Y(p) - c[1] - .003, .026), np.abs(Z(p) - c[2]) - .009, .002), c - .06, c + .06, .0034, "C_Hips", .4)
    # a helmet without a face: smooth, one doorway drawn on it, a slit of light
    hc = h + V(0, .088, -.004); R = V(.128, .172, .148); HB = (h + V(-.18, -.14, -.21), h + V(.18, .33, .22)); skull = lambda p: smin(ell(p, hc, R), cap(p, hc + V(0, -.05, -.030), hc + V(0, -.135, -.052), .088, .050), .05) ; cut = lambda p: h[1] - .058 + .10 * clip(Z(p) - h[2], -.12, .2) - Y(p); door = lambda p: np.where(Z(p) < h[2] - .02, np.where(Y(p) > h[1] + .115, np.hypot(X(p), Y(p) - h[1] - .115) - .054, both(np.abs(X(p)) - .054, h[1] - .002 - Y(p))), 9.)
    P["helm"] = Part(lambda p: smax(np.abs(skull(p) + .006 * (door(p) < 0)) - .0070, both(cut(p), .0040 - np.abs(door(p)), .0042 - np.abs(X(p)) - 9. * ((Z(p) > h[2]) | (np.abs(Y(p) - h[1] - .085) > .060))), .002), *HB, .0042, "C_Head", .3)
    P["helm_line"] = Part(lambda p: both(np.abs(skull(p)) - .0052, np.abs(cut(p) + .010) - .004), *HB, .0036, "C_Head", .35); P["helm_door"] = Part(lambda p: both(np.abs(skull(p) + .002) - .0052, np.abs(door(p)) - .0044), *HB, .0034, "C_Head", .35); P["helm_light"] = Part(lambda p: both(np.abs(skull(p) + .005) - .0060, np.abs(X(p)) - .0050, np.abs(Y(p) - h[1] - .085) - .062, Z(p) - h[2]), *HB, .0032, "C_Head", .4)
    stand(P, s, open_=.0, y1=.070, y0=-.045, r=.098, flare=.30); P["collar_line"] = Part(lambda p: both(P["collar"].f(p) - .0025, np.abs(Y(p) - neck - .058 + .30 * clip(-Z(p), 0, .1)) - .0045), P["collar"].lo, P["collar"].hi, .0040, "C_Neck", .3)
    # the two leaves of a gate on the back; in a fight they come loose and make a wall
    R_, top, foot = .47, neck - .02, hip - .30; DB = ((-.62, foot - .04, .06), (.62, neck + .52, .46))
    def leaf(p): x = np.abs(X(p)); a = .30; z0 = .235; u = x * cos(a) - (Z(p) - z0) * sin(a); v = x * sin(a) + (Z(p) - z0) * cos(a); y = Y(p); e = both(np.where(y > top, np.hypot(u, y - top) - R_, u - R_), .026 - u, foot + .22 * clip(u - .10, 0, 1) - y); return u, y, v, e
    inner = lambda e: np.abs(e + .050)
    P["door"] = Part(lambda p: (lambda u, y, v, e: smax(e, np.abs(v) - .0105, .003))(*leaf(p)), *DB, .0062, "C_UpperChest", .22)
    P["door_line"] = Part(lambda p: (lambda u, y, v, e: both(low(np.abs(e + .005) - .0085, inner(e) - .0048), np.abs(v) - .0145))(*leaf(p)), *DB, .0048, "C_UpperChest", .28)
    P["door_light"] = Part(lambda p: (lambda u, y, v, e: both(low(np.abs(e + .092) - .0038, np.abs(u - .026) - .0060, both(np.abs(arch(u - .215, y - top + .02, .060)) - .0038)), np.abs(v) - .0140, e - .001))(*leaf(p)), *DB, .0046, "C_UpperChest", .3)
    P["door_arm"] = Part(lambda p: low(box(p, (0, neck - .19, .150), (.070, .095, .035), .012), *[rope(p, [V(x * .045, y, .165), V(x * .080, y + .01, .205), V(x * .110, y, .252)], (.017, .015)) for x in (-1, 1) for y in (neck - .13, neck - .26)]), (-.28, neck - .40, .08), (.28, neck - .02, .33), .0050, "C_UpperChest", .3)
    return P

# ---- the general --------------------------------------------------------------------------------------
def general(s):
    P = {}; hip, neck, h, arm = sizes(s); w = hip + .045
    Coat(P, s, lambda p: 0 * Y(p) - 1., w - .010, .478, out=.014, flare=.012); front_panel(P, s, w, neck - .045, .036, .046, .024); stand(P, s, open_=.07, y1=.050, r=.064, flare=.16); P["collar_line"] = Part(lambda p: both(P["collar"].f(p) - .0025, np.abs(Y(p) - neck - .035 + .30 * clip(-Z(p), 0, .1)) - .0045), P["collar"].lo, P["collar"].hi, .0040, "C_Neck", .3)
    belt_(P, s, w, .017, .028); c = surf(s, 0, w, .034); P["buckle"] = Part(lambda p: smax(arch(X(p) - c[0], Y(p) - c[1] - .003, .019), np.abs(Z(p) - c[2]) - .008, .002), c - .05, c + .05, .0032, "C_Hips", .4)
    skirts(P, w, lambda th: .16 + 0 * th, .10, .90, .94, 8, .96); slacks(P, s, .38, .008, .003); boots(P, s, lambda p: .43 + 0 * Y(p)); cuffs(P, s, .405, .488, .026)
    for n in ('tail', 'tail_line', 'lining'): P[n].on = 'gown'      # so long that it has to follow the legs
    C = Cape(P, s, .20, .185, .155, out=.140, back=.20, folds=27., deep=.018); C.sign(P, 0, hip + .02, .085)
    face_paint(P, h, [l for x in (-1, 1) for l in ([(x * .026, .012), (x * .032, .001), (x * .033, -.007)], [(x * .036, .0335), (x * .049, .0315), (x * .060, .0350)])], sample="Sendagaya_Shino", w=.0008)      # her years
    # cords from the shoulder to the buttons
    q = [(V(.128, arm + .045, -.020), y, d) for y, d in ((neck - .10, .055), (neck - .15, .085))]; ropes = [[a, V(.128, arm - .02, -.095 ), V(.100, y - d, surf(s, .100, y - d, .044)[2]), surf(s, .050, y, .038)] for a, y, d in q]; P["cord"] = Part(lambda p: low(*[rope(p, r_, (.0052, .0052), n=6) for r_ in ropes]), (.02, neck - .30, -.22), (.17, arm + .09, .03), .0034, "C_UpperChest", .35)
    # what is left of her children, pinned where others wear medals, and the only colours in her army
    pin = lambda x, y, o=.030: surf(s, -x, y, o); B = ((-.19, neck - .32, -.27), (-.04, neck - .03, -.02)); a, b, c_, d = pin(.088, neck - .085), pin(.128, neck - .092), pin(.090, neck - .170, .036), pin(.134, neck - .160, .034)
    star = lambda q, r: (lambda t, k: k * cos(((t / TAU * 5) % 1 - .5) * TAU / 5) - r * .62 + .30 * r * (np.abs(((t / TAU * 5) % 1 - .5)) * 2 - .5) * -1)(np.arctan2(X(q), Y(q)), np.hypot(X(q), Y(q)))
    P["m_ribbon"] = Part(lambda p: low(*[both(np.abs(X(p) - k[0]) - .0095, np.abs(Y(p) - k[1] + .006) - .016, np.abs(Z(p) - k[2] - .001 - (Y(p) - k[1]) * .35) - .0050) for k in (a, b)]), *B, .0026, "C_UpperChest", .5)
    P["m_star"] = Part(lambda p: (lambda q: both(star(q, .017), np.abs(Z(q)) - .0045))(at(p, *(a + V(0, -.033, -.012)))), *B, .0024, "C_UpperChest", .5)      # a paper star
    P["m_button"] = Part(lambda p: (lambda q: both(np.hypot(X(q), Y(q)) - .0145, np.abs(Z(q)) - .0045, *[.0022 - np.hypot(X(q) - x * .0042, Y(q) - y * .0042) for x in (-1, 1) for y in (-1, 1)]))(at(p, *(b + V(0, -.034, -.012)))), *B, .0022, "C_UpperChest", .5)      # a button of a small coat
    P["m_frame"] = Part(lambda p: (lambda q: both(np.abs(np.maximum(np.abs(X(q)) - .021, np.abs(Y(q)) - .024)) - .0036, np.abs(Z(q)) - .0055))(at(p, *c_)), *B, .0024, "C_UpperChest", .5); P["m_photo"] = Part(lambda p: (lambda q: both(np.abs(X(q)) - .020, np.abs(Y(q)) - .023, np.abs(Z(q)) - .0030))(at(p, *c_)), *B, .0026, "C_UpperChest", .5); P["m_faces"] = Part(lambda p: (lambda q: both(low(*[low(np.hypot(X(q) - x, Y(q) - y) - .0052, smax(np.hypot((X(q) - x) * 1.1, Y(q) - y + .0185) - .0092, -.0205 - Y(q), .001)) for x, y in ((-.0095, .009), (.0095, .003))]), np.abs(Z(q)) - .0048))(at(p, *c_)), *B, .0018, "C_UpperChest", .5)      # their picture
    P["m_bird"] = Part(lambda p: (lambda q: low(ell(q, (0, 0, 0), (.015, .009, .007)), ell(q, (.012, .008, 0), (.0075, .0072, .0066)), both(np.abs(X(q) + .016) - .008, np.abs(Y(q) - .002) - .35 * np.abs(X(q) + .008), np.abs(Z(q)) - .004)))(at(p, *d)), *B, .0022, "C_UpperChest", .5); P["m_beak"] = Part(lambda p: cap(at(p, *d), (.018, .008, 0), (.026, .007, 0), .0030, .0008), *B, .0020, "C_UpperChest", .5)      # a wooden bird
    # two small shoes on a ribbon at the belt
    r0 = surf(s, -.105, w - .006, .040); shoes = [r0 + V(-.020, -.110, -.036), r0 + V(.018, -.140, -.046)]; SB = (r0 - V(.08, .19, .10), r0 + V(.07, .03, .05)); P["m_lace"] = Part(lambda p: low(*[rope(p, [r0, (r0 + k) / 2 + V(0, .02, -.010), k + V(0, .020, .008)], (.0026, .0026)) for k in shoes]), *SB, .0024, "C_Hips", .5)
    P["m_shoe"] = Part(lambda p: low(*[(lambda q: smax(smin(ell(q, (0, 0, -.012), (.0135, .0125, .025)), cap(q, (0, .002, .010), (0, .016, .011), .0125, .0125), .008), both(-.009 - Y(q), Y(q) - .018), .002))(turn(at(p, *k), 1, t)) for k, t in zip(shoes, (.5, -.35))]), *SB, .0026, "C_Hips", .5); P["m_sole"] = Part(lambda p: low(*[(lambda q: smax(np.hypot(X(q) / .0145, (Z(q) + .006) / .031) * .0145 - .0145, np.abs(Y(q) + .010) - .0030, .001))(turn(at(p, *k), 1, t)) for k, t in zip(shoes, (.5, -.35))]), *SB, .0024, "C_Hips", .5)
    # a thin sword at her side
    a_, b_ = V(.205, w + .045, -.115), V(.265, .30, .300); u = (b_ - a_) / L(b_ - a_); P["sheath"] = Part(lambda p: low(cap(p, a_ + u * .02, b_, .0145, .0085)), (.12, .24, -.20), (.33, w + .12, .36), .0044, "C_Hips", .3); g_ = a_ - u * .125; P["hilt"] = Part(lambda p: low(cap(p, a_, g_, .0100, .0088), L(p - g_) - .0135, both(np.abs(L(p - a_ + u * .01) - .030) - .0040, np.abs((p - a_ + u * .01) @ u) - .007), *[both(np.abs(L(p - a_ - u * k) - .015) - .0045, np.abs((p - a_ - u * k) @ u) - .006) for k in (.05, .22)]), (.10, w - .28, -.26), (.32, w + .20, .10), .0034, "C_Hips", .35)
    # grey hair, combed back into a knot
    sc = V(.099, .118, .108); H = Locks(h, 5, sc); H.cap((40, 39, 30, 4, -14, -26, -30)); wob = H.wob
    for lift, N, k0 in ((.016, 27, 0.), (.027, 22, .03)):
        for phi in np.linspace(-172, 172, N):
            f_ = abs(phi); e0 = float(np.interp(f_, (0, 40, 62, 78, 95, 130, 180), (41, 40, 32, 6, -12, -24, -28))) + wob(1.5); H.lock(look(phi, e0), 180 - np.sign(phi) * min(24, (180 - f_) * .35), 40 + wob(5), [], .0230, lift + .012 * (f_ < 60) * (lift > .015), 24, k0)
    for sd, n_ in ((-1, 2), (1, 4)):      # a wave sweeps from the parting over the temple
        for k in range(n_): y = .052 - .020 * k; H.lock(look(-14 + sd * 5, 50 + 5 * k), sd * (52 + 5 * k), 30 - 7 * k, [(sd * .117, y - .012, -.030 + .012 * k), (sd * .114, y - .012, .030), (sd * .090, y + .004, .076), (sd * .040, y + .030, .108)], .0190, .032 - .003 * k, 30)
    for x in (-1, 1): H.lock(look(x * 50, 44), x * 66, 26, [(x * .104, .010, -.072), (x * .106, -.045, -.064), (x * .098, -.090, -.070)], .0060, .020, 22)      # one thin lock on either side has its own will
    kc = h + V(0, .090, 0) + look(180, 42) * (sc + .040)
    for j in range(16): t_ = j * TAU / 16; e1 = dirs(look(180, 42))[1]; e2 = dirs(look(180, 42))[2]; nn = look(180, 42); pts = [(kc - H.c) + (e1 * np.cos(t_ + a) + e2 * np.sin(t_ + a)) * r_ + nn * z for a, r_, z in ((0, .058, -.020), (.5, .062, .004), (1.1, .046, .026), (1.8, .022, .034), (2.4, .006, .032))]; H.lock(pts[0] / H.scalp, 180, 42, pts, .0150, .010, 22, .999)
    hair(P, H, h); P["pin"] = Part(lambda p: low(cap(p, kc + V(-.105, .040, .010), kc + V(.100, -.020, .022), .0036, .0030), (lambda q: both(low(np.abs(arch(X(q), Y(q), .014)) - .0028), np.abs(Z(q)) - .0035))(at(p, *(kc + V(.112, -.022, .022))))), kc - .15, kc + .15, .0028, "C_Head", .4)
    P["earring"] = Part(lambda p: low(*[L(at(p, float(h[0]) + x * .099, h[1] + .010, h[2] + .004)) - .0075 for x in (-1, 1)]), h + V(-.13, -.03, -.03), h + V(.13, .04, .05), .0028, "C_Head", .5)
    return P

CAST = {      # name: sample, skin picture from, shapes, what to keep of the body, iris colours
    "res_common": ("Sakurada_Fumiriya", "HairSample_Male", common, keep(.545, 1.52, bald), ((20, 54, 110), (150, 214, 255))),
    "res_engineer": ("Sendagaya_Shibu", "Sendagaya_Shibu", engineer, keep(.485, 1.24), ((14, 70, 96), (130, 236, 246))),
    "res_elite": ("Sakurada_Fumiriya", "HairSample_Male", elite, rule(off + ("Face", "Eye"), bald, lambda c: np.abs(c[:, 0]) > .575), ((20, 54, 110), (150, 214, 255))),
    "res_general": ("Sendagaya_Shino", "Sendagaya_Shino", general, keep(.462, 1.27, bald), ((50, 66, 96), (176, 200, 226)))}
T.GLOVES.update(res_common=.545, res_engineer=.485, res_elite=.575, res_general=.462)
if __name__ == "__main__":
    T.CAST.update({n: (*c, off) for n, c in CAST.items()}); T.main(FOLDER, sys.argv[2:] or list(CAST))

"""The Concord, the gentle faction that sees saints in children with great magic: three mages, the archmage, a holy child and the founder.

The owner chose on 24 December 2026: clothes of classic medieval fantasy, like mages, with something of a choir of saints (broken halos
that float behind the head, light magic); only the elite covers the face; the founder is an archmage who does not age, with the one
whole halo. Names, the mark (a star in a broken ring), colours and what floats beside them are Claude's picks, open to change.

con_common    the common one: a hooded mage's robe, a staff on the back, a book at the belt
con_singer    the specialist: sings the magic of the others stronger; the pages of the song turn round her
con_veiled    the elite: a deep hood, a golden face that sleeps, rays of a halo that broke
con_archmage  the public leader: the great hat, a staff that floats beside her
con_child     the holy child everyone venerates, in a mantle made for someone larger
con_founder   the founder, the last enemy: young for fifty years

Usage: python tools/sculpt/concord.py <folder with the samples> [names]. Needs what trainers.py needs.
Colours are in godot/showcase/concord.gd.
"""
import trainers as T
from trainers import *
from act2_trainers import sizes, off, shirt
from anime_hair import TAU, Locks, falls, look
from wild_raiders import Coat, belt_, boots, slacks, stand
from ascendants import surf, long_hair
from restorers import Cape, skirts, keep, bald, worn, FOLDER
from raiders import hair as raiders_hair

# ---- what they share -----------------------------------------------------------------------------------
def star(x, y, r):
    """A star with four long points."""
    x, y = np.abs(x), np.abs(y); return low(x * 3.4 + y, x + y * 3.4, (x + y) * 1.9) * .30 - r * .30
def mark(x, y, r):
    """Their mark: a ring that is open at the top right, and a star in it. Returns ring, star."""
    a = np.arctan2(x, y); return both(np.abs(np.hypot(x, y) - r) - .085 * r, (.34 - np.abs(a - .75)) * r), star(x, y, .72 * r)
def arc(p, c, r, a0, a1, t, n=(0, 0, 1)):
    """A piece of a ring round c from the angle a0 to a1 (0 is up, to the character's right), square in section."""
    q = frame(p, c, n) if n != (0, 0, 1) else at(p, *c); m, half = (a0 + a1) / 2, (a1 - a0) / 2; a = np.abs((np.arctan2(X(q), Y(q)) - m + np.pi) % TAU - np.pi); k = np.hypot(X(q), Y(q)); return both(np.abs(k - r) - t, np.abs(Z(q)) - t * .8, (a - half) * r)
def halo(P, c, r, pieces, rays=(), on="C_Head", t=.0085, stars=()):
    """A halo behind the head. pieces: (from, to, how far it has drifted outwards); rays: (angle, inner, outer, width)."""
    c = V(*c); o = lambda a0, a1, d: c + V(np.sin((a0 + a1) / 2), np.cos((a0 + a1) / 2), 0) * d; R = r + max([.03] + [d for *_, d in pieces] + [b - r for _, _, b, _ in rays]) + .05; B = (c - V(R, R, .05), c + V(R, R, .05))
    P["halo"] = Part(lambda p: low(*[arc(p, o(*q), r, q[0], q[1], t) for q in pieces]), *B, .0046, on, .3)
    P["halo_light"] = Part(lambda p: low(*[both(arc(p, o(*q), r - t * 2.6, q[0] + .03, q[1] - .03, t * .42)) for q in pieces]), *B, .0036, on, .35)
    if rays: P["ray"] = Part(lambda p: low(*[(lambda u, v: both((np.abs(v) - w * clip((b - u) / (b - a_), 0, 1) * clip((u - a_) / .02 + .3, 0, 1)) * .9, a_ - u, u - b, np.abs(Z(p) - c[2]) - .0055))((X(p) - c[0]) * np.sin(a) + (Y(p) - c[1]) * np.cos(a), (X(p) - c[0]) * np.cos(a) - (Y(p) - c[1]) * np.sin(a)) for a, a_, b, w in rays]), *B, .0044, on, .3)
    if stars: P["halo_star"] = Part(lambda p: low(*[both(star(X(p) - c[0] - k * np.sin(a), Y(p) - c[1] - k * np.cos(a), q), np.abs(Z(p) - c[2]) - .006) for a, k, q in stars]), *B, .0036, on, .35)
def wide_sleeves(P, s, x0, x1, r1, folds=5):
    """Sleeves that open like bells, with a gold band and a lining."""
    a = s.at["R_LowerArm"]; H = s.at["R_Hand"]; X_ = lambda p: np.abs(X(p)); t = lambda p: clip((X_(p) - x0) / (x1 - x0), -.1, 1.05); r = lambda p: .052 + (r1 - .052) * np.maximum(t(p), 0) ** 1.35; cy = lambda p: a[1] + (H[1] - a[1]) * t(p) - .42 * (r(p) - .052)
    def g(p): y, z = Y(p) - cy(p), Z(p) - a[2]; k = np.arctan2(z, y); return np.hypot(y, z) - r(p) * (1 + .055 * np.maximum(t(p), 0) * sin(k * folds)), X_(p) - x1 + .030 * (1 + cos(k)) * (r1 > .08)
    B = ((-x1 - .04, a[1] - r1 * 1.7 - .03, -r1 - .06), (x1 + .04, a[1] + r1 + .05, r1 + .06))
    P["sleeve"] = Part(lambda p: (lambda d, e: smax(np.abs(d) - .0062, both(x0 - X_(p), e), .004))(*g(p)), *B, .0054, "body", .25); P["sleeve_in"] = Part(lambda p: (lambda d, e: both(np.abs(d + .0145) - .0050, x0 + .05 - X_(p), e + .008))(*g(p)), *B, .0058, "body", .25)
    P["sleeve_band"] = Part(lambda p: (lambda d, e: both(np.abs(d) - .0090, np.abs(e + .030) - .0130))(*g(p)), *B, .0046, "body", .3); P["sleeve_line"] = Part(lambda p: (lambda d, e: both(np.abs(d) - .0094, low(np.abs(e + .004) - .0045, np.abs(e + .054) - .0036)))(*g(p)), *B, .0042, "body", .3)
def robe(P, s, w, hem, start, f=1., folds=6, wide=1., band=.052, n=22, under=.10, slim=1.):
    """The skirt of the robe, open in front, its band with stars, and the long gown beneath it."""
    deep = w - hem + .06; skirts(P, w, lambda th: hem + 0 * th, start, deep, f, folds, wide); prof = flare(w, f, wide); B = ((-.38, w - deep, -.38), (.38, w + .02, .39)); g = lambda p: tails(p, w, prof, lambda th: hem + 0 * th, start, folds=folds, deep=.035)
    P["tail_band"] = Part(lambda p: (lambda k: both(np.abs(k[1]) * .9 - .0118, np.abs(k[3] + band) - .026, Y(p) - w + .06))(g(p)), *B, .0052, "gown", .25, hang=w - .12)
    def stars(p): _, e, th, edge = g(p); q = hem + band; u = ((th / TAU * n) % 1 - .5) * TAU / n * np.hypot(X(p), Z(p)); d1 = star(u, Y(p) - q, .024); v = ((Y(p) - q) / .085 % 1 - .5) * .085; d2 = np.where((edge > -band - .03) & (Y(p) > q + .05), star(v, edge + band, .024), 9.); return both(np.abs(e) * .9 - .0150, low(np.where(np.abs(th) > start + .1, d1, 9.), d2), Y(p) - w + .10)
    P["tail_star"] = Part(stars, *B, .0044, "gown", .3, hang=w - .12)
    for k in ("tail", "tail_line", "lining"): P[k].on = "gown"
    if under is not None: up = [(a, x * q * slim, z * q * slim) for (a, x, z), q in zip(prof, (.93, .90, .85, .82))]; UB = ((-.36, under - .04, -.36), (.36, w + .02, .36)); P["gown"] = Part(lambda p: shell(p, w, under, up, 9, .045)[0], *UB, .0066, "gown", .2, hang=w - .12); P["gown_line"] = Part(lambda p: (lambda k: both(np.abs(k[1]) * .9 - .0092, np.abs(Y(p) - under - .030 - .012 * sin(k[2] * 9)) - .0075))(shell(p, w, under, up, 9, .045)), *UB, .0050, "gown", .3, hang=w - .12)
def mantle(P, s, r, out=.036, tips=0, deep=.03, name="mantle", gap=.0, flat=.95):
    """A short round cape over both shoulders. tips: whether its hem has points."""
    neck = s.at["C_Neck"][1]; c = V(0, neck + .02, .01)
    def round_(p): q = at(p, *c); x = np.abs(X(p)); u = x + clip((x - .14) / .06, 0, 1) * Z(p); return np.sqrt(X(q) ** 2 + (Y(q) * flat) ** 2 + Z(q) ** 2) - r + (deep * (1 - 2 * np.abs(u / .090 % 1 - .5)) if tips else .012 * np.abs(sin(u * 36)))
    top = lambda p: Y(p) - neck - .030 - 9 * (np.abs(X(p)) > .11); front = lambda p: np.where(Z(p) < 0, gap - np.abs(X(p)), -9.)
    lift = lambda p: out + .10 * clip(np.abs(X(p)) - .13, 0, .12) + .004 * sin(around(p) * 14); B = ((-r - .06, neck - r - .06, -.30), (r + .06, neck + .10, .30)); f = lambda p: np.abs(s.skin(p) - lift(p))
    P[name] = Part(lambda p: smax(f(p) - .0072, both(round_(p), top(p), front(p)), .005), *B, .0056, "body", .22); P[name + "_line"] = Part(lambda p: both(f(p) - .0102, np.abs(both(round_(p), front(p)) + .010) - .0062, top(p)), *B, .0044, "body", .3)
def front_stole(P, s, w, x0, half, bottom, prof, out=.040, n=5):
    """A long band that hangs down on both sides in front, with stars on it. prof: the skirt it lies on."""
    neck, hip = s.at["C_Neck"][1], s.at["C_Hips"][1]; ys_ = [a[0] for a in prof][::-1]; rx, rz = (lambda p, i=i: np.interp(Y(p), ys_, [a[i] for a in prof][::-1]) for i in (1, 2)); mid = lambda p: x0 + .10 * clip(w + .10 - Y(p), 0, .9) * .4 - .045 * clip((Y(p) - neck + .14) / .14, 0, 1.2); u = lambda p: np.abs(X(p)) - mid(p)
    lay = lambda p: .008 + rz(p) * np.sqrt(np.maximum(1 - (X(p) / rx(p)) ** 2, .1)) * 1.06 + .016; up = lambda p: clip((Y(p) - w + .02) / .07, 0, 1); body_ = lambda p: np.where(Z(p) < 0, s.skin(p) - out, 9.); sheet = lambda p: body_(p) * up(p) + (-Z(p) - lay(p)) * .92 * (1 - up(p)); e = lambda p: both(np.abs(u(p)) - half - .012 * clip(w - Y(p), 0, .5), bottom - .04 * np.abs(u(p)) / half - Y(p), Y(p) - neck + .005)
    def on(v):
        t = clip((neck - .16 - v[:, 1]) / .22, 0, 1); g = clip((hip - v[:, 1]) / .22, 0, 1) * .86; r = clip(.5 + v[:, 0] / .19, 0, 1); return {"C_UpperChest": 1 - t, "C_Hips": t * (1 - g), "L_UpperLeg": t * g * (1 - r), "R_UpperLeg": t * g * r}
    B = ((-.26, bottom - .07, -.46), (.26, neck + .05, .0)); hang = w
    P["stole"] = Part(lambda p: smax(np.abs(sheet(p)) * .9 - .0060, e(p), .003), *B, .0052, on, .25, hang=hang); P["stole_line"] = Part(lambda p: both(np.abs(sheet(p)) * .9 - .0086, np.abs(e(p) + .006) - .0036), *B, .0040, on, .3, hang=hang)
    ys = np.linspace(bottom + .07, neck - .12, n); P["stole_star"] = Part(lambda p: both(np.abs(sheet(p)) * .9 - .0092, low(*[star(u(p), Y(p) - y, half * 1.25) for y in ys])), *B, .0040, on, .35, hang=hang)
def flare(w, f=1., wide=1.): return [(w, .172 * f, .150 * f), (w - .10, .196 * f, .176 * f), (w - .32, .226 * f * wide, .222 * f * wide), (w - .80, .275 * f * wide, .295 * f * wide)]
def lay_hair(P, C, arm, names=("hair",)):
    """What falls down the back lies on the cape: each height is pressed flat and moved onto the cloth, so that the locks keep their order."""
    v = np.concatenate([P[n].mesh[0] for n in names]); v = v[Z(v) > .05]; ys = np.linspace(v[:, 1].min(), arm + .12, 16); near = np.array([np.percentile(Z(q), 6) if len(q) else np.nan for q in (v[np.abs(v[:, 1] - y) < .03] for y in ys)]); near = np.interp(ys, ys[~np.isnan(near)], near[~np.isnan(near)])
    for n in names: v, *more = P[n].mesh; v = v.copy(); k = clip((arm + .10 - Y(v)) / .16, 0, 1) * clip((Z(v) - .02) / .06, 0, 1); k = k * k * (3 - 2 * k); flat = C.z(v) + .012 + np.maximum(Z(v) - np.interp(Y(v), ys, near), 0) * .40; v[:, 2] += k * (flat - Z(v)); P[n].mesh = (v.astype(np.float32), *more)
def brooch(P, c, r, on="C_UpperChest", name="clasp"):
    c = V(*c); B = (c - 1.6 * r - .01, c + 1.6 * r + .01); P[name] = Part(lambda p: (lambda q: both(np.abs(Z(q)) - .0065, mark(X(q), Y(q), r)[0]))(at(p, *c)), *B, .0030, on, .4); P[name + "_light"] = Part(lambda p: (lambda q: both(np.abs(Z(q) + .002) - .0070, mark(X(q), Y(q), r * 1.1)[1]))(at(p, *c)), *B, .0028, on, .4)
def staff(P, a, b, on, head="crook", r=.0125, k=1.):
    """A wooden staff from a up to b; its head bends round a star of light."""
    a, b = V(*a), V(*b); l = float(L(b - a)); u = (b - a) / l; q = lambda p: frame(p, b, u, (0, 0, 1)); R = .21 * k; B = (np.minimum(a, b) - .08, np.maximum(a, b) + R + .10); t = lambda p: (p - a) @ u
    side = np.cross(u, V(0, 0, 1)); side /= L(side); up = lambda x, y: b + side * x * k + u * y * k
    crook = [b - u * .02, up(.050, .035), up(.088, .110), up(.045, .185), up(-.035, .178), up(-.060, .115), up(-.022, .080)]
    P["staff"] = Part(lambda p: low(cap(p, a, b, r * .72, r) + .0012 * sin(t(p) * 60), rope(p, crook, (r * 1.05, r * .95, r * .75, r * .35), .004)), *B, .0044, on, .3)
    P["staff_ring"] = Part(lambda p: low(*[both(np.abs(L(p - a - t(p)[..., None] * u) - r) - .0055, np.abs(t(p) - l * f) - .012) for f in (.03, .62, .96)]), *B, .0038, on, .35)
    c = up(.010, .118); P["staff_light"] = Part(lambda p: (lambda d: low(L(d) - .016 * k, *[cap(p, c, c + v * .042 * k, .010 * k, .001) for v in (u, -u, side, -side)]))(p - c), *B, .0034, on, .4)
def book(P, c, on, w=.052, h=.070, d=.020, tilt=0.):
    c = V(*c); q = lambda p: turn(at(p, *c), 1, tilt); B = (c - .11, c + .11); P["book"] = Part(lambda p: (lambda a: low(both(np.abs(X(a)) - w, np.abs(Y(a)) - h, np.abs(np.abs(Z(a)) - d) - .0045), both(np.abs(X(a) + w) - .005, np.abs(Y(a)) - h, np.abs(Z(a)) - d - .004)))(q(p)), *B, .0040, on, .35); P["book_page"] = Part(lambda p: (lambda a: both(np.abs(X(a) - .000) - w + .006, np.abs(Y(a)) - h + .006, np.abs(Z(a)) - d + .003))(q(p)), *B, .0044, on, .35)
    P["book_mark"] = Part(lambda p: (lambda a: low(both(np.abs(np.abs(Z(a)) - d - .004) - .0035, mark(X(a), Y(a), .026)[0]), both(np.abs(np.abs(X(a)) - w + .008) - .008, np.abs(np.abs(Y(a)) - h + .008) - .008, np.abs(np.abs(Z(a)) - d - .002) - .0055)))(q(p)), *B, .0032, on, .4)

# ---- the common one ------------------------------------------------------------------------------------
def common(s):
    P = {}; hip, neck, h, arm = sizes(s); w = hip + .055
    shirt(P, s, w, .010); Coat(P, s, lambda p: .018 + .052 * clip((Y(p) - w) / (neck - w), 0, 1) ** 1.4, w - .010, .430, out=.017, flare=.004); belt_(P, s, w, .020, .030); robe(P, s, w, .19, .30, 1.0, 7, 1.02); slacks(P, s, .30); boots(P, s, lambda p: .36 + 0 * Y(p))
    wide_sleeves(P, s, .400, .570, .128); mantle(P, s, .235, .036, 0, name="mantle", gap=.030)
    # the hood, thrown back: folds round the neck and a long tip
    n = neck + .012; P["hood"] = Part(lambda p: smin(low(*[np.hypot(np.hypot(X(p) / 1.05, Z(p) - .012) - q, (Y(p) - n - y - .22 * (Z(p) - .006)) * .80) - t - .0030 * sin(around(p) * 5 + Y(p) * 70) for q, y, t in ((.084, .018, .025), (.104, -.014, .026))]), rope(p, [(0, n + .02, .110), (0, n - .05, .165), (.012, n - .17, .185), (.004, n - .29, .200)], (.062, .070, .040, .006)), .035), (-.18, neck - .36, -.17), (.18, neck + .11, .27), .0052, "C_UpperChest", .22)
    brooch(P, surf(s, 0, neck - .085, .050), .024); c = surf(s, .130, w - .075, .050); book(P, c + V(.030, -.030, .030), "C_Hips", .044, .060, .018, -.75)
    P["cord"] = Part(lambda p: low(rope(p, [surf(s, -.05, w, .038), surf(s, -.075, w - .02, .060) + V(0, -.05, 0), V(-.095, w - .20, -.215), V(-.090, w - .34, -.245)], (.0062, .0062)), cap(p, V(-.090, w - .34, -.245), V(-.090, w - .40, -.250), .010, .016)), (-.16, w - .45, -.32), (0, w + .05, -.08), .0036, "skirt", .35)
    staff(P, (.215, hip - .34, .235), (-.150, neck + .16, .215), "C_UpperChest"); halo(P, h + V(0, .115, .175), .185, [(-2.55, .15, 0), (.95, 2.55, 0), (.30, .55, .035), (.66, .82, .060)]); return P

# ---- the specialist ------------------------------------------------------------------------------------
def singer(s):
    P = {}; hip, neck, h, arm = sizes(s); w = hip + .060
    Coat(P, s, lambda p: 0 * Y(p) - 1., w - .010, .400, out=.014, flare=.004); belt_(P, s, w, .016, .026); robe(P, s, w, .13, .20, .90, 8, .98, n=20, under=.075); boots(P, s, lambda p: .30 + 0 * Y(p))
    wide_sleeves(P, s, .330, .482, .122); stand(P, s, open_=.10, y1=.046, r=.066, flare=.20); P["collar_line"] = Part(lambda p: both(P["collar"].f(p) - .0025, np.abs(Y(p) - neck - .032 + .30 * clip(-Z(p), 0, .1)) - .0045), P["collar"].lo, P["collar"].hi, .0040, "C_Neck", .3)
    mantle(P, s, .285, .034, True, .040); front_stole(P, s, w, .062, .024, .42, flare(w, .90, .98), .046, 6); brooch(P, surf(s, 0, neck - .060, .052), .024)
    # the song: pages that float round her, with lines of light
    sheets = [(a, hip + .02 + .10 * np.sin(a * 2 + .6), .47 + .02 * np.sin(a * 5), .16 * np.cos(a * 3)) for a in np.linspace(.62, TAU - .62, 8)]
    def page(p, k):
        a, y, r, tl = sheets[k]; q = at(p, r * np.sin(a), y, -r * np.cos(a)); u, z = X(q) * np.cos(a) + Z(q) * np.sin(a), X(q) * np.sin(a) - Z(q) * np.cos(a); v = Y(q); u, v = u * np.cos(tl) + v * np.sin(tl), -u * np.sin(tl) + v * np.cos(tl); return u, v, z - 1.3 * u ** 2 + .010 * sin(v * 28)
    SB = ((-.62, hip - .22, -.62), (.62, hip + .28, .62)); on = "C_Hips"
    P["page"] = Part(lambda p: low(*[(lambda u, v, z: both(np.abs(z) - .0042, np.abs(u) - .062, np.abs(v) - .086))(*page(p, k)) for k in range(8)]), *SB, .0050, on, .28); P["page_light"] = Part(lambda p: low(*[(lambda u, v, z: both(np.abs(z) - .0070, low(*[both(np.abs(v - y - .006 * sin(u * 60 + k)) - .0026, np.abs(u) - .050) for y in (.050, .018, -.014, -.046)], *[np.hypot(u - x, v - y) - .0072 for x, y in ((-.03, .056), (.012, .024), (.034, -.006), (-.014, -.040))])))(*page(p, k)) for k in range(8)]), *SB, .0040, on, .35)
    halo(P, h + V(0, .110, .165), .170, [(-1.35, -.12, .012), (.30, 1.75, .0), (2.05, 2.75, .030), (-2.9, -1.75, .020)], stars=((.09, .185, .040),))
    P["earring"] = Part(lambda p: low(*[both(star(Z(p) - h[2] - .004, Y(p) - h[1] + .018, .024), np.abs(np.abs(X(p) - h[0]) - .098) - .0035) for _ in (0,)]), h + V(-.13, -.06, -.04), h + V(.13, .03, .05), .0026, "C_Head", .5); worn(P, FOLDER / "HairSample_Female.vrm", h, skip=("_02",), only=lambda k, v: v[:, 1].max() < 1.6503); return P

# ---- the elite ----------------------------------------------------------------------------------------
def veiled(s):
    P = {}; hip, neck, h, arm = sizes(s); w = hip + .050
    Coat(P, s, lambda p: 0 * Y(p) - 1., w - .010, .440, out=.018, flare=.006); belt_(P, s, w, .030, .034); robe(P, s, w, .07, .26, 1.10, 9, 1.08, band=.066, under=.03); del P["coat_line"]; wide_sleeves(P, s, .380, .595, .158); boots(P, s, lambda p: .30 + 0 * Y(p))
    mantle(P, s, .285, .050, True, .050, name="mantle2"); mantle(P, s, .230, .066, 0, name="mantle"); front_stole(P, s, w, .075, .034, .24, flare(w, 1.10, 1.08), .084, 7)
    # the hood stands, deep and pointed; in it a golden face that sleeps
    hc = h + V(0, .085, .012); HB = (h + V(-.22, -.20, -.22), h + V(.22, .40, .30)); out_ = lambda p: smin(smin(ell(p, hc, V(.142, .178, .158)), rope(p, [hc + V(0, .10, .02), hc + V(0, .20, .075), hc + V(0, .245, .175)], (.095, .045, .004)), .05), cap(p, hc + V(0, -.10, .0), hc + V(0, -.22, .010), .115, .130), .05); opening = lambda p: np.hypot(X(p) / .092, (Y(p) - h[1] - .055) / .138) - 1
    P["cowl"] = Part(lambda p: smax(np.abs(out_(p)) - .0085, np.where(Z(p) < h[2] + .0, -opening(p) * .09, -9.), .004), *HB, .0052, "C_Head", .22); P["cowl_line"] = Part(lambda p: both(np.abs(out_(p)) - .0120, np.abs(opening(p) - .06) * .09 - .0062, Z(p) - h[2]), *HB, .0042, "C_Head", .3)
    f = lambda p: ell(p, h + V(0, .070, -.030), V(.086, .124, .102)); nose = lambda p: cap(p, h + V(0, .072, -.128), h + V(0, .034, -.139), .006, .010); face = lambda p: smin(f(p), nose(p), .018)
    lid = lambda p: (lambda x, y: np.abs(y + .010 - 5.5 * (x - .036) ** 2) - .0030 + 9 * clip(np.abs(x - .036) - .021, 0, 1))(np.abs(X(p) - h[0]), Y(p) - h[1] - .060); lips = lambda p: np.abs(Y(p) - h[1] - .004 - 2.6 * X(p) ** 2) - .0024 + 9 * clip(np.abs(X(p)) - .019, 0, 1)
    P["face"] = Part(lambda p: smax(np.abs(face(p)) - .0060, Z(p) - h[2] + .015, .003), h + V(-.12, -.08, -.17), h + V(.12, .21, .03), .0036, "C_Head", .35); P["face_dark"] = Part(lambda p: both(np.abs(face(p)) - .0076, low(lid(p), lips(p), np.abs(X(p)) * 1.0 - .0018 + 9 * clip(np.abs(Y(p) - h[1] - .150) - .030, 0, 1)), Z(p) - h[2]), h + V(-.10, -.05, -.17), h + V(.10, .20, 0), .0026, "C_Head", .45)
    P["tear"] = Part(lambda p: both(np.abs(face(p)) - .0080, low(*[both(np.abs(X(p) - x * (.040 + .10 * (h[1] + .045 - Y(p)))) - .0030, Y(p) - h[1] - .044, h[1] - .040 - Y(p)) for x in (-1, 1)]), Z(p) - h[2]), h + V(-.10, -.06, -.17), h + V(.10, .08, 0), .0026, "C_Head", .45)
    halo(P, h + V(0, .125, .215), .245, [(-2.5, -1.25, .0), (-1.10, -.30, .025), (.05, .90, .0), (1.15, 1.75, .050), (1.95, 2.55, .015)], [(a, .275 + .02 * (i % 2), .37 + .07 * (i % 2) - .05 * (i in (3, 8)), .016) for i, a in enumerate(np.linspace(-1.9, 1.9, 13)) if i not in (5, 10)], "C_UpperChest", .0105)
    brooch(P, surf(s, 0, neck - .105, .100), .036); return P

# ---- the archmage -------------------------------------------------------------------------------------
def archmage(s):
    P = {}; hip, neck, h, arm = sizes(s); w = hip + .070
    Coat(P, s, lambda p: 0 * Y(p) - 1., w - .010, .400, out=.013, flare=.002); belt_(P, s, w, .013, .024); robe(P, s, w, .045, .16, .90, 9, 1.10, band=.060, n=26, under=.035); wide_sleeves(P, s, .310, .495, .168, 6); boots(P, s, lambda p: .30 + 0 * Y(p))
    stand(P, s, open_=.55, y1=.105, r=.070, flare=.55, on="C_UpperChest"); P["collar_line"] = Part(lambda p: both(P["collar"].f(p) - .0025, np.abs(Y(p) - neck - .094 + .30 * clip(-Z(p), 0, .1)) - .0050), P["collar"].lo, P["collar"].hi, .0040, "C_UpperChest", .3)
    mantle(P, s, .215, .032, True, .034); brooch(P, surf(s, 0, neck - .075, .052), .028); C = Cape(P, s, .10, .165, .20, out=.140, back=.26, folds=26., deep=.020, bow=2., inner=(.0150, .0050)); sky(P, C, hip, arm)
    # the hat: a wide brim that dips, a tall crown that bends back, stars under the brim
    c = h + V(0, .186, .020); q = lambda p: turn(at(p, *c), 0, .20); brim = lambda p: (lambda a: Y(a) - .030 * cos(2 * np.arctan2(X(a), Z(a))) * (np.hypot(X(a), Z(a)) / .3) ** 2 + .050 * clip(np.hypot(X(a), Z(a)) - .11, 0, 1) - .006 * sin(np.arctan2(X(a), Z(a)) * 5) * (np.hypot(X(a), Z(a)) > .15))(q(p)); rr = lambda p: np.hypot(X(q(p)), Z(q(p)) * .96); HB = (h + V(-.37, .02, -.38), h + V(.37, .72, .44))
    P["hat"] = Part(lambda p: smin(smax(np.abs(brim(p)) - .0070, both(rr(p) - .285, .085 - rr(p)), .005), smax(np.abs(rope(q(p), [(0, -.01, 0), (0, .13, .010), (.008, .27, .050), (.022, .37, .125), (.030, .385, .215)], (.126, .104, .066, .034, .006), .02)) - .0075, -.004 - Y(q(p)), .004), .018), *HB, .0060, "C_Head", .22)
    P["hat_line"] = Part(lambda p: both(np.abs(brim(p)) - .0100, np.abs(rr(p) - .279) - .0075), *HB, .0046, "C_Head", .3); P["hat_band"] = Part(lambda p: (lambda a: both(np.abs(rope(a, [(0, -.01, 0), (0, .13, .010), (.008, .27, .050)], (.126, .104, .066), .02)) - .0120, np.abs(Y(a) - .034) - .017))(q(p)), *HB, .0046, "C_Head", .3)
    S = [(k * TAU / 14 + .1, .170 + .070 * ((k * 5) % 3) / 2, .018 + .010 * (k % 3 == 0)) for k in range(14)]; P["hat_star"] = Part(lambda p: (lambda a: both(np.abs(brim(p) + .006) - .0045, low(*[star(X(a) - r * np.sin(t), Z(a) - r * np.cos(t), k) for t, r, k in S])))(q(p)), *HB, .0038, "C_Head", .35)
    tip = c + V(.030, .315, .31); P["hat_charm"] = Part(lambda p: low(cap(p, tip + V(0, .02, -.02), tip + V(0, -.05, 0), .0022, .0022), both(star(X(p) - tip[0], Y(p) - tip[1] + .085, .046), np.abs(Z(p) - tip[2]) - .006)), tip - .12, tip + .08, .0032, "C_Head", .4)
    staff(P, (.47, .16, -.05), (.47, neck + .06, -.05), "C_Hips", k=1.25); hx = c + V(0, .17, .045); HX = (hx - .30, hx + .30); up = (0, 1, .34)      # her halo has broken too; it circles the hat
    P["halo"] = Part(lambda p: low(*[arc(p, hx, .215, a0, a1, .0085, up) for a0, a1 in ((-2.9, -1.2), (-.75, .75), (1.05, 1.35), (1.75, 2.75))]), *HX, .0044, "C_Head", .3); P["halo_light"] = Part(lambda p: low(*[arc(p, hx, .190, a0, a1, .0034, up) for a0, a1 in ((-2.8, -1.3), (-.65, .65), (1.85, 2.65))]), *HX, .0034, "C_Head", .35)
    P["hair"] = T.Ready(waves(h, 11, .74), falls(h)); lay_hair(P, C, arm); P["fringe"] = T.Ready(raiders_hair(FOLDER / "Darkness_Shibu.vrm", h, ("_02", "HairBack_00_HAIR"), None)((1.02, 1.02, 1.03), (0, -.002, -.002)), "C_Head")
    P["earring"] = Part(lambda p: both(star(Z(p) - h[2] - .004, Y(p) - h[1] + .022, .030), np.abs(np.abs(X(p) - h[0]) - .098) - .0035), h + V(-.13, -.07, -.04), h + V(.13, .03, .05), .0026, "C_Head", .5); return P
def sky(P, C, hip, arm):
    """Stars scattered down the cape, thicker towards the hem."""
    R = np.random.default_rng(9); S = [((R.random() - .5) * (.28 + .42 * k), arm - .22 - (arm - .36) * k, .014 + .026 * R.random()) for k in np.linspace(.02, .98, 34)]; flat = lambda p: (Z(p) - C.z(p)) * .82 - .0080; P["cape_star"] = Part(lambda p: both(np.abs(flat(p)) - .0040, C.e(p) + .03, low(*[star(X(p) - x, Y(p) - y, r) for x, y, r in S])), *C.B, .0046, C.on, .3, hang=C.hang)
def waves(h, seed=11, l0=.62, spread=1.):
    """Long hair for the back and the sides, in soft waves, without a fringe."""
    H = Locks(h, seed); H.cap(); part = lambda z, x=.0: V(x, .95, z)
    for layer, (lift, long_, w, N) in enumerate(((.016, l0, .050, 13), (.028, l0 * .84, .046, 11), (.036, l0 * .62, .036, 10))):
        for phi in np.linspace(96, 264, N) + (layer % 2) * 5:
            r = np.radians(phi + H.wob(3)); x, z = np.sin(r), -np.cos(r); l = long_ * (1 - .08 * abs(x)) + H.wob(.04); o = .012 * layer; f = .035 * np.sin(phi * .3 + layer * 2)
            H.lock(part(.30 + .5 * H.R.random(), .04 * np.sign(x)), phi, -4 - 6 * H.R.random(), [(x * (.112 + o), -.11, .030 + z * (.085 + o)), (x * (.125 + o) + f, -.23, .070 + z * (.095 + o)), (x * (.135 + o) * spread - f, -.11 - l * .45, .100 + z * (.095 + o)), (x * .145 * spread + f, -.11 - l * .75, .115 + z * (.095 + o)), (x * .125 * spread - f, -.10 - l, .120 + z * (.105 + o))], w, lift, 36)
    for s in (-1, 1):
        for phi, l, w, lift in ((84, .23, .024, .020), (96, .26, .028, .030), (74, .20, .018, .024)):
            r = np.radians(phi); x, z = s * np.sin(r), -np.cos(r); H.lock(part(-.05, s * .04), s * phi, 2, [(x * .120, -.06, z * .10 + .004), (x * .130, -.16, z * .10 - .010), (x * .118 + s * .012, -.06 - l * .55, z * .09 - .050), (x * .130, -.06 - l * .82, z * .09 - .072), (x * .108, -.06 - l, z * .09 - .068)], w, lift, 32)
    return H.mesh()

# ---- the holy child -----------------------------------------------------------------------------------
def child(s):
    P = {}; hip, neck, h, arm = sizes(s); w = hip + .10
    Coat(P, s, lambda p: 0 * Y(p) - 1., w - .010, .380, out=.018, flare=.006); B = ((-.38, .05, -.38), (.38, w + .03, .38)); top = np.linspace(.05, .22, 171, dtype=np.float32); fx = float(top[np.argmax(s.skin(np.stack([top, 0 * top + w, 0 * top], -1)[:, None])[:, 0] > .010)]); prof = [(w, fx, s.reach(w, .010)), (w - .05, fx + .030, s.reach(w, .010) + .028), (w - .12, .204, .186), (w - .40, .250, .245), (w - .90, .320, .330)]
    P["gown"] = Part(lambda p: shell(p, w, .10, prof, 8, .05)[0], *B, .0066, "gown", .2, hang=w - .1); P["gown_line"] = Part(lambda p: (lambda k: both(np.abs(k[1]) * .9 - .0092, low(np.abs(Y(p) - .150 - .012 * sin(k[2] * 8)) - .010, np.abs(Y(p) - .185 - .012 * sin(k[2] * 8)) - .004)))(shell(p, w, .10, prof, 8, .05)), *B, .0050, "gown", .3, hang=w - .1); P["sash"] = Part(lambda p: trunk(s, p, .028, w - .028, w + .028, .26, .0085), (-.24, w - .05, -.24), (.24, w + .05, .22), .0050, "C_Hips", .3)
    wide_sleeves(P, s, .310, .505, .142); mantle(P, s, .300, .046, 0, name="mantle2"); mantle(P, s, .205, .062, True, .030); C = Cape(P, s, .055, .185, .24, out=.170, back=.24, folds=22., deep=.022, bow=2., inner=(.0150, .0050)); sky(P, C, hip, arm)
    brooch(P, surf(s, 0, neck - .095, .098), .040); front_stole(P, s, w, .080, .030, .30, prof, .082, 5)
    # a rabbit made of cloth, tucked under the sash: the only thing here that is the child's own
    c = surf(s, -.105, w + .010, .052) + V(-.010, -.010, -.020); RB = (c - .16, c + .17); P["rabbit"] = Part(lambda p: low(smin(ell(p, c + V(0, .050, 0), V(.032, .029, .027)), ell(p, c, V(.030, .040, .024)), .006), *[cap(p, c + V(x * .014, .072, 0), c + V(x * (.020 + .020 * (x > 0)), .128 - .035 * (x > 0), -.012 * (x > 0)), .0100, .0085) for x in (-1, 1)], *[cap(p, c + V(x * .020, .014, -.012), c + V(x * .046, -.010, -.022), .010, .009) for x in (-1, 1)], *[cap(p, c + V(x * .014, -.030, -.006), c + V(x * .020, -.074, -.016), .0115, .0110) for x in (-1, 1)]), *RB, .0034, "C_Hips", .35); P["rabbit_eye"] = Part(lambda p: low(*[L(p - c - V(x * .012, .054, -.0262)) - .0046 for x in (-1, 1)], both(np.abs(X(p) - c[0]) - .012, np.abs(Y(p) - c[1] - .024 - .3 * np.abs(X(p) - c[0])) - .006, np.abs(Z(p) - c[2] + .026) - .008)), *RB, .0024, "C_Hips", .5)
    # a crown of small lights, one for each year they have been prayed to
    hc = h + V(0, .120, .165); n = 12; pts = [(hc + V(np.sin(a) * .215, np.cos(a) * .215, 0), .046 if k % 3 == 0 else .030) for k, a in enumerate(np.arange(n) * TAU / n)]; KB = (hc - V(.29, .29, .04), hc + V(.29, .29, .04))
    P["halo_star"] = Part(lambda p: low(*[both(star(X(p) - q[0], Y(p) - q[1], r), np.abs(Z(p) - q[2]) - .006) for q, r in pts]), *KB, .0036, "C_Head", .35); halo(P, hc, .160, [(-2.9, -.25, 0), (.25, 2.9, 0)], t=.0060)
    P["fillet"] = Part(lambda p: both(np.abs(ell(p, h + V(0, .085, .004), V(.112, .128, .122))) - .0055, np.abs(Y(p) - h[1] - .118 + .10 * (Z(p) - h[2])) - .0048), h + V(-.15, .06, -.16), h + V(.15, .19, .17), .0036, "C_Head", .35); worn(P, FOLDER / "Darkness_Shibu.vrm", h, skip=("HairBack_00_HAIR", "_02")); P["strands_back"] = T.Ready(raiders_hair(FOLDER / "Darkness_Shibu.vrm", h, ("_01", "_02", "_03"))((1, 1, 1), (0, 0, 0)), "C_Head"); return P

# ---- the founder --------------------------------------------------------------------------------------
def founder(s):
    P = {}; hip, neck, h, arm = sizes(s); w = hip + .060
    Coat(P, s, lambda p: 0 * Y(p) - 1., w - .010, .440, out=.016, flare=.004); belt_(P, s, w, .026, .030); robe(P, s, w, .035, .24, 1.04, 10, 1.10, band=.070, n=28, under=.025, slim=.93); wide_sleeves(P, s, .370, .600, .176, 7); boots(P, s, lambda p: .30 + 0 * Y(p))
    stand(P, s, open_=.30, y1=.075, r=.078, flare=.30); P["collar_line"] = Part(lambda p: both(P["collar"].f(p) - .0025, np.abs(Y(p) - neck - .064 + .30 * clip(-Z(p), 0, .1)) - .0050), P["collar"].lo, P["collar"].hi, .0040, "C_Neck", .3)
    mantle(P, s, .300, .036, True, .050, name="mantle2"); mantle(P, s, .215, .050, 0); front_stole(P, s, w, .070, .032, .16, flare(w, 1.04, 1.10), .070, 8); C = Cape(P, s, .025, .205, .27, out=.165, back=.34, folds=24., deep=.022, bow=2., inner=(.0150, .0050)); sky(P, C, hip, arm); brooch(P, surf(s, 0, neck - .095, .086), .036)
    # the only whole halo: two rings, a star at each hour
    halo(P, h + V(0, .110, .235), .285, [(-3.1415, 3.1415, 0)], [(a, .315, .43 if i % 2 == 0 else .375, .013) for i, a in enumerate(np.arange(24) * TAU / 24)], "C_UpperChest", .0110, [(a, .235, .040) for a in np.arange(12) * TAU / 12])
    P["hair"] = T.Ready(waves(h, 5, .92, 1.05), falls(h)); P["fringe"] = T.Ready(raiders_hair(FOLDER / "Sakurada_Fumiriya.vrm", h, ("HairBack_00_HAIR",), lambda k, v: (v - h)[:, 2].min() < -.07)((1.02, 1.02, 1.03), (0, .002, -.002)), "C_Head")
    lay_hair(P, C, arm); return P

T.GLOVES["con_veiled"] = .48
CAST = {      # name: sample, skin picture from, shapes, what to keep of the body, iris colours
    "con_common": ("Sakurada_Fumiriya", "HairSample_Male", common, keep(.480, 1.40), ((70, 34, 12), (240, 180, 96))),
    "con_singer": ("Sendagaya_Shibu", "Sendagaya_Shibu", singer, keep(.400, 1.24, bald), ((60, 30, 110), (206, 170, 255))),
    "con_veiled": ("Sakurada_Fumiriya", "HairSample_Male", veiled, rule(off + ("Face", "Eye"), bald, lambda c: np.abs(c[:, 0]) > .490), ((90, 60, 10), (255, 220, 120))),
    "con_archmage": ("Sendagaya_Shino", "Sendagaya_Shino", archmage, keep(.400, 1.24, bald), ((96, 60, 8), (255, 214, 110))),
    "con_child": ("Darkness_Shibu", "HairSample_Female", child, keep(.400, 1.24, bald), ((120, 80, 10), (255, 236, 150))),
    "con_founder": ("Sakurada_Fumiriya", "HairSample_Male", founder, keep(.490, 1.46, bald), ((110, 74, 10), (255, 236, 150)))}
if __name__ == "__main__": T.CAST.update({n: (*c, off) for n, c in CAST.items()}); T.main(FOLDER, sys.argv[2:] or list(CAST))

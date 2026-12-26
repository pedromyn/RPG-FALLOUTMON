"""Dresses the soldiers who hold the drowned town: a tram conductor, a postman and a crossing guard, in the uniforms of the old world.

They have a face and hair like everybody else, and an enamel half mask over nose and mouth that breathes through glowing crystals.
Their sand-coloured uniforms are torn at the hem and carry the plates, crystals and lit traces of the machines they serve; each fights with a tool of the trade.
They share the hero's body, whose own clothes give the sculpted ones their fit; the hair is that of other CC0 VRoid samples.
Usage: python tools/sculpt/soldiers.py <folder with the .vrm samples> [conductor] [postman] [guard] [tools]
"""
import sys
import people, sculpt
from people import *
from fitted import Body, four
from villagers import shell, skeleton
JOBS = []       # every shape is only noted down at first; write() then works them out side by side
def note(job): JOBS.append(job); return len(JOBS) - 1
mesh = lambda f, lo, hi, h, keep=.3: note(lambda: thin(f, sculpt.mesh(f, lo, hi, h), keep))
split = lambda f, boxes, h, keep=.3: note(lambda: thin(f, people.split(f, boxes, h), keep))
def run(i): return JOBS[i]()
def both(name, f, lo, hi, h): i = mesh(f, lo, hi, h); return {f"{name}_r": i, f"{name}_l": note(lambda: mirror(JOBS[i]()))}
X, Y, Z = (lambda p: p[..., 0]), (lambda p: p[..., 1]), (lambda p: p[..., 2])
far = lambda p: np.full(p.shape[:-1], 9., np.float32)
SKIN = None
def layer(p, out, t): return np.abs(SKIN(p) - out) - t
def dots(p, places, r, out): return np.minimum.reduce([np.where(Z(p) < 0, L(np.stack([X(p) - x, Y(p) - y, (SKIN(p) - out) * 1.1], -1)) - r, 9.) for x, y in places])

least_ = lambda *a: np.minimum.reduce(a)
# ---- the half mask, on the hero's face --------------------------------------------
FACE = None
def mask_edge(p):                             # over the nose, under the cheekbones, up to the ears and along the jaw
    x, y = np.abs(X(p)), Y(p); top = np.interp(x, [0, .010, .022, .040, .062, .085, .100], [1.6050, 1.6020, 1.5890, 1.5850, 1.5920, 1.6030, 1.6080]); low = np.interp(x, [0, .025, .050, .070, .090, .105], [1.5230, 1.5260, 1.5400, 1.5580, 1.5820, 1.5960]); return np.maximum(np.maximum(y - top, low - y), Z(p) - .004).astype(np.float32)
def shell_(p):                                # close to the cheeks, with a hard ridge that hides the nose
    x, y, z = np.abs(X(p)), Y(p), Z(p); d = FACE(p) - .0065; ridge = np.maximum(np.maximum(x * .80 - z * .60 - .0870 - .20 * np.clip(1.585 - y, 0, .1), -z - .1335 + .55 * np.clip(y - 1.572, 0, 1) + .30 * np.clip(1.550 - y, 0, 1)), np.maximum(-.06 + 0 * z, z + .06)); return smin(d, ridge, .008)
mask = lambda p: smax(shell_(p), mask_edge(p), .004)
mask_trim = lambda p: np.maximum(shell_(p) - .0022, np.abs(mask_edge(p) + .0015) - .0032)
def mask_slots(p): x, y = np.abs(X(p)), Y(p); return np.maximum(np.maximum(np.abs(shell_(p)) - .0018, np.abs(((y + .35 * x - 1.541) / .0105) % 1 - .5) * .0105 - .0018), np.maximum(np.maximum(np.abs(y + .35 * x - 1.557) - .0160, np.abs(x - .015) - .0085), Z(p) + .07))
def tin(p, at, to, r, h):                      # a breathing pod: a ribbed drum with a ring, and the crystal inside it. Gives (drum, crystal)
    n = V(*to) / L(V(*to)); q = p - V(*at); t = q @ n; e = q - t[..., None] * n; k = L(e); drum = smax(k - r - .0012 * np.sin(t * 700), np.abs(t - h / 2) - h / 2, .003); drum = np.maximum(drum, -np.maximum(k - r * .66, h * .55 - t)); u = np.cross(n, V(0, 1, 0)); u /= L(u); v = np.cross(u, n); a, b = np.abs(e @ u), np.abs(e @ v)
    return drum, np.maximum(np.maximum(a, a * .5 + b * .866) - r * .56 + .5 * np.clip(t - h * .8, 0, 1), np.maximum(t - h * 1.08, -t))
PODS = [((s * .049, 1.5580, -.0860), (s * .86, -.16, -.62), .0200, .0260) for s in (-1, 1)]
filters = lambda tins: (lambda p: least_(*[tin(p, *t)[0] for t in tins])); holes = lambda tins: (lambda p: least_(*[tin(p, *t)[1] for t in tins]))
def trace(u, v, pts, w=.0030, dots_=()):       # a lit line with corners, and its nodes
    d = 9.
    for a, b in zip(pts, pts[1:]): a, b = np.float32(a), np.float32(b); ab = b - a; f = np.clip(((u - a[0]) * ab[0] + (v - a[1]) * ab[1]) / (ab @ ab), 0, 1); d = np.minimum(d, np.hypot(u - a[0] - f * ab[0], v - a[1] - f * ab[1]) - w)
    for a, b, k in dots_: d = np.minimum(d, np.maximum(np.abs(np.abs(u - a) + np.abs(v - b) - k), 0) - w * .8)
    return d
def torn_(th, seed=0.): return .055 * np.abs(((th * 1.9 + seed) % 1) - .5) ** 1.5 * 2.8 * (.5 + .5 * np.sin(th * 5 + seed * 7)) + .020 * np.abs(((th * 6.3 + seed) % 1) - .5)       # how far a hem is worn away
def torn(f, th_of, low, seed): return lambda p: np.maximum(f(p), (low + torn_(th_of(p), seed) - Y(p)) * .7)
around = lambda p: np.arctan2(X(p), -(Z(p) + .012))
def hem_rune(e, th, y, r, t=.0105, every=.19):    # the trace that runs around a coat, above the hem
    u = ((th * r / every) % 1) * every; return np.maximum(np.abs(e) - t, np.maximum(trace(u, y, [(0, 0), (.055, 0), (.080, .026), (.125, .026), (.150, 0), (every, 0)], .0034, [(.1025, .062, .0125)]), .004 - np.minimum(np.pi - np.abs(th), 9)))
# ---- plates of pale steel over the cloth -------------------------------------------
LAMES = ((.122, .192, .040), (.180, .232, .033), (.221, .268, .026))
def pauldron(p, side=-1, out=0., cut=.0): a = X(p) * side; return least_(*[smax(layer(p, out + o + .16 * np.clip(a - (x0 + x1) / 2, -.03, .05), .0052 - cut * .2), np.maximum(np.maximum(np.abs(a - (x0 + x1) / 2) - (x1 - x0) / 2, np.abs(Z(p) - .004) - .090 + .28 * np.abs(a - x0)), 1.375 - Y(p)), .004) for x0, x1, o in LAMES])
def pauldron_rim(p, side=-1, out=0.):
    a = X(p) * side; return least_(*[np.maximum(np.maximum(layer(p, out + o + .16 * np.clip(a - (x0 + x1) / 2, -.03, .05), .0074), 1.372 - Y(p)), np.maximum(np.maximum(np.abs(a - (x0 + x1) / 2) - (x1 - x0) / 2 - .001, np.abs(Z(p) - .004) - .091 + .28 * np.abs(a - x0)), np.minimum(x1 - .0085 - a, 9) * 1.)) for x0, x1, o in LAMES])
def on_plate(p, side, out, at):               # flat on top of the first plate: two directions along it, one outwards
    y = np.linspace(1.36, 1.56, 400, dtype=np.float32); col = np.stack([np.full(400, side * at, np.float32), y, np.full(400, .004, np.float32)], -1); up = y[np.argmax(SKIN(col) > out + .046)]; c = V(side * at, up, .004); e = .012
    n = V(*[float(SKIN((c + d)[None])[0] - SKIN((c - d)[None])[0]) for d in np.eye(3, dtype=np.float32) * e]); n[2] = 0; n /= L(n); t = V(n[1], -n[0], 0); q = p - c; return q @ t, Z(q), q @ n
def six(u, v): u, v = np.abs(u), np.abs(v); return np.maximum(u * .866 + v * .5, v)
def gem(p, side=-1, out=0., at=.152): u, v, w = on_plate(p, side, out, at); return np.maximum(six(u, v) - .0185 + .8 * np.clip(w - .004, 0, 1), np.abs(w) - .011)
def gem_ring(p, side=-1, out=0., at=.152): u, v, w = on_plate(p, side, out, at); return np.maximum(np.abs(six(u, v) - .0225) - .0045, np.abs(w) - .0085)
bracer = lambda p: smax(layer(p, .023 + .10 * np.clip(.462 - np.abs(X(p)), 0, .1), .0062), np.abs(np.abs(X(p)) - .457) - .048 + .20 * np.clip(Z(p), 0, 1), .004)
bracer_rim = lambda p: np.maximum(layer(p, .023 + .10 * np.clip(.462 - np.abs(X(p)), 0, .1), .0084), np.abs(np.abs(np.abs(X(p)) - .457) - .043 + .20 * np.clip(Z(p), 0, 1)) - .0045)
bracer_rune = lambda p: np.maximum(np.maximum(layer(p, .023 + .10 * np.clip(.462 - np.abs(X(p)), 0, .1), .0078), -np.sign(Y(p) - 1.400) * .02), trace(np.abs(X(p)) - .457, np.abs(Z(p) - .004), [(-.030, 0), (-.010, 0), (.004, .014), (.030, .014)], .0030))
# ---- the breathing hose, from one pod to a tank on the belt of the chest -----------
HOSE = [(.066, 1.552, -.100), (.088, 1.535, -.140), (.100, 1.485, -.190), (.104, 1.420, -.210), (.100, 1.350, -.185)]
def hose(p):
    d, at, pts = far(p), 0., [V(*a) for a in HOSE]
    for a, b in zip(pts, pts[1:]): ab = b - a; l = L(ab); f = np.clip((p - a) @ ab / (l * l), 0, 1); d = np.minimum(d, L(p - a - f[..., None] * ab) - .0110 - .0022 * np.sin((at + f * l) * 620)); at += l
    return d
hose_box = lambda p: np.minimum(box(p, (.100, 1.285, -.172), (.034, .046, .016), .008), box(p, (.100, 1.328, -.175), (.020, .010, .020), .004)); tank = lambda p: box(p, (.100, 1.280, -.184), (.020, .030, .012), .006)

# ---- cloth that follows the body -----------------------------------------------
def jacket(p, low=.93): x = np.abs(X(p)); return smax(smax(layer(p, .015, .0060), np.maximum(Y(p) - 1.485 + .10 * np.clip(-Z(p), 0, .1), x - .590), .005), np.where(x < .26, low - Y(p), -9.), .005)
collar = lambda p: smax(np.abs(np.hypot(X(p), (Z(p) - .004) * .94) - .086 - .10 * np.clip(1.475 - Y(p), 0, .1)) - .0065, np.maximum(1.445 - Y(p), Y(p) - 1.505 + np.where(Z(p) < 0, .020 * np.exp(-(X(p) / .02) ** 2), 0)), .005)
def high_collar(p):                           # stands up to the cheeks and falls open at the front
    a = np.abs(np.arctan2(X(p), -Z(p))); r = .092 + .22 * np.clip(Y(p) - 1.47, 0, .2) + .10 * np.clip(1.475 - Y(p), 0, .1); top = 1.572 + .012 * np.cos(a) - .10 * np.clip(.75 - a, 0, 1); return smax((np.abs(np.hypot(X(p), (Z(p) - .010) * .94) - r) - .0065) * .95, np.maximum(np.maximum(1.445 - Y(p), Y(p) - top), (.30 + 1.6 * np.clip(Y(p) - 1.47, 0, .2) - a) * .1), .005)
collar_line = lambda p: np.maximum(high_collar(p) - .0035, np.abs(Y(p) - 1.560 - .012 * np.cos(np.arctan2(X(p), -Z(p))) + .10 * np.clip(.75 - np.abs(np.arctan2(X(p), -Z(p))), 0, 1)) - .0050)
cuffs = lambda p: smax(layer(p, .019, .0085), np.abs(np.abs(X(p)) - .553) - .040, .005)
cuff_line = lambda p: smax(layer(p, .023, .0075), np.minimum(np.abs(np.abs(X(p)) - .520), np.abs(np.abs(X(p)) - .537)) - .0045, .002)
def clock(p, x, y, out, part):               # every soldier's badge: an enamel clock stopped at ten past ten, like the town's
    a, b = X(p) - x, Y(p) - y; k = np.hypot(a, b); q = np.stack([a, b, 0 * a], -1); d = np.where(Z(p) < 0, SKIN(p) - out, 9.); s = {"clock": k - .033, "clock_rim": np.abs(k - .034) - .0055, "clock_ink": np.minimum.reduce([cap(q, (0, 0, 0), (.012, .009, 0), .0036, .0028), cap(q, (0, 0, 0), (-.018, .010, 0), .0036, .0026)] + [L(q - V(.024 * np.sin(h * np.pi / 2), .024 * np.cos(h * np.pi / 2), 0)) - .0034 for h in range(4)])}[part]
    return np.maximum(np.abs(d) - {"clock": .006, "clock_rim": .010, "clock_ink": .0085}[part], s)
def sash(p, side, out=.022, w=.017):          # a strap over one shoulder; side +1: from the left shoulder to the right hip
    a, b = V(-.115 * side, 1.46, 0), V(.165 * side, 1.02, 0); u = (b - a) / L(b - a); n = V(-u[1], u[0], 0); return smax(smax(layer(p, out, .0045), np.abs((p - a) @ n) - w, .003), np.maximum(np.abs(X(p)) - .185, .985 - Y(p)), .004)
def belt_(p, y=1.0, out=.026): return smax(layer(p, out, .0065), np.maximum(np.abs(Y(p) - y) - .021, np.abs(X(p)) - .25), .004)
def buckle_(p, y=1.0): q = np.where(Z(p) < 0, SKIN(p) - .034, 9.); m = np.maximum(np.abs(X(p)), np.abs(Y(p) - y) * 1.15); return np.maximum(np.maximum(np.abs(q) - .006, m - .030), .019 - m)
def ribbon(p, pts, w, t=.0035):
    d = far(p)
    for a, b in zip(pts, pts[1:]): a, b = V(*a), V(*b); ab = b - a; f = np.clip(((p - a) @ ab) / (ab @ ab), 0, 1); q = p - a - f[..., None] * ab; d = np.minimum(d, np.maximum(np.abs(X(q)) - w, np.hypot(Y(q), Z(q)) - t))
    return d
# ---- the conductor --------------------------------------------------------------
SK = (.985, .31, (.166, .140), (.262, .250))
coat = lambda p: shell(p, *SK, 9, .055, .0070, .10)[0]
def coat_line(p): _, e, th, t = shell(p, *SK, 9, .055, .0070, .10); return np.maximum(np.abs(e) - .0110, np.maximum(np.minimum(np.abs(Y(p) - .362 - .012 * np.sin(th * 9)) - .0065, np.abs(np.abs(th) - .135) * .2 - .0040), np.maximum(.32 - Y(p), (.115 - np.abs(th)) * .15)))
coat_rune = lambda p: (lambda s: hem_rune(s[1], s[2], Y(p) - .455, .245))(shell(p, *SK, 9, .055, .0070, .10))
def coat_patch(p): _, e, th, t = shell(p, *SK, 9, .055, .0070, .10); u, v = (th + 1.15) * .22, Y(p) - .60; return np.maximum(np.abs(e) - .0115, np.maximum(np.abs(u + .2 * v) - .045, np.abs(v - .2 * u) - .050))
def coat_stitch(p): _, e, th, t = shell(p, *SK, 9, .055, .0070, .10); u, v = (th + 1.15) * .22, Y(p) - .60; a, b = u + .2 * v, v - .2 * u; run = np.where(np.abs(a) / .045 > np.abs(b) / .050, b, a); return np.maximum(np.abs(e) - .0145, np.maximum(np.abs(run / .020 % 1 - .5) * .020 - .0036, np.abs(np.maximum(np.abs(a) - .045, np.abs(b) - .050)) - .010))
flap = lambda p: np.maximum(np.maximum(layer(p, .018, .0062), np.maximum(X(p) - .080 - .10 * np.clip(Y(p) - 1.25, 0, .2), -X(p) - .5)), np.maximum(np.maximum(.94 - Y(p), Y(p) - 1.455), np.maximum(Z(p) + .01, -.02 - X(p))))
flap_line = lambda p: np.maximum(np.maximum(layer(p, .021, .0068), np.abs(X(p) - .080 - .10 * np.clip(Y(p) - 1.25, 0, .2)) - .0045), np.maximum(np.maximum(.94 - Y(p), Y(p) - 1.455), Z(p) + .01))
C_BUTTONS = [(s * (.052 + .10 * max(y - 1.25, 0)), y) for s in (-1, 1) for y in (1.075, 1.165, 1.255, 1.345)]
def cap_axes(p, tip=.10): return np.stack([X(p), Y(p) - 1.725 - tip * Z(p) * -1, Z(p)], -1)
def c_cap(p):
    q = cap_axes(p); y = Y(q); r = np.interp(y, [-.02, .035, .060, .078, .100], [.123, .126, .160, .163, .118]).astype(np.float32); e = np.hypot(X(q), (Z(q) - .000) * .95); return smax(e - r, np.maximum(-.022 - y, y - .098 - .010 * np.clip(-Z(q) * 8, -1, 1)), .012)
c_band = lambda p: (lambda q: np.maximum(np.abs(np.hypot(X(q), Z(q) * .95) - .126) - .0045, np.abs(Y(q) - .006) - .020))(cap_axes(p))
visor = lambda p, r=.150, y=1.722: smax(np.maximum(np.hypot(X(p) * 1.12, Z(p) + .030) - r, -(np.hypot(X(p), Z(p)) - .108)), np.maximum(np.abs(Y(p) - y - .42 * (Z(p) + .12) + .9 * X(p) ** 2 * 1.5) - .0050, Z(p) + .055), .004)
def wheel_badge(p, c, r):                     # a tram wheel
    q = p - V(*c); u, v = X(q), Y(q); k = np.hypot(u, v); a = np.arctan2(u, v); return np.maximum(np.minimum.reduce([np.abs(k - r * .82) - r * .20, k - r * .24, np.maximum(np.abs(((a / (np.pi / 3)) % 1 - .5) * np.pi / 3 * k) - r * .11, k - r * .9)]), np.abs(Z(q)) - .007)
def satchel(p): d = box(p, (.236, .800, -.015), (.034, .066, .082), .018); d = np.minimum(d, box(p, (.246, .836, -.015), (.034, .036, .088), .014)); return d
satchel_clip = lambda p: np.minimum.reduce([box(p, (.282, .800, z), (.005, .016, .010), .003) for z in (-.055, .025)])
tape_pts = [(.225, .87, -.085), (.232, .80, -.112), (.222, .68, -.120), (.240, .56, -.150), (.228, .44, -.140), (.250, .33, -.175), (.240, .25, -.160)]
tape = lambda p: np.maximum(ribbon(p, tape_pts, .021), -np.maximum(np.hypot(X(p) - .232, (Y(p) / .052 % 1 - .5) * .052) - .0065, .1 * 0 - 1))
changer = lambda p: np.minimum.reduce([np.maximum(np.hypot(X(p) + .105 - i * .024, Z(p) + .165) - .0115, np.abs(Y(p) - .985) - .042) for i in range(3)] + [box(p, (-.081, .945, -.165), (.042, .008, .016), .004)])
# ---- the postman ------------------------------------------------------------------
PK = (.985, .80, (.166, .140), (.200, .176))
p_skirt = lambda p: shell(p, *PK, 8, .04, .0070, .06)[0]
def p_line(p): _, e, th, t = shell(p, *PK, 8, .04, .0070, .06); return np.maximum(np.abs(e) - .0110, np.maximum(np.abs(Y(p) - .826) - .0065, (.07 - np.abs(th)) * .15))
p_rune = lambda p: (lambda s: hem_rune(s[1], s[2], Y(p) - .858, .190, every=.17))(shell(p, *PK, 8, .04, .0070, .06))
P_BUTTONS = [(0., y) for y in (1.07, 1.14, 1.21, 1.28, 1.35, 1.42)]
p_line2 = lambda p: np.maximum(np.maximum(layer(p, .019, .0065), np.abs(np.abs(X(p)) - .030 - .14 * np.clip(Y(p) - 1.24, 0, .2)) - .0045), np.maximum(np.maximum(1.03 - Y(p), Y(p) - 1.44), Z(p) + .01))
def kepi(p): q = cap_axes(p, .06); y = Y(q); r = np.interp(y, [-.02, .07, .095], [.123, .106, .096]).astype(np.float32); return smax(np.hypot(X(q), Z(q) * .95) - r, np.maximum(-.022 - y, y - .088), .010)
kepi_band = lambda p: (lambda q: np.maximum(np.abs(np.hypot(X(q), Z(q) * .95) - .1215 + .12 * np.clip(Y(q), 0, 1)) - .0050, np.minimum(np.abs(Y(q) + .006) - .015, np.abs(Y(q) - .078) - .005)))(cap_axes(p, .06))
def neck_flap(p): e = np.hypot(X(p), Z(p) * .95) - .126 - .16 * np.clip(1.72 - Y(p), 0, .3) - .006 * np.sin(np.arctan2(X(p), Z(p)) * 9) * np.clip((1.72 - Y(p)) * 8, 0, 1); return smax(np.abs(e) - .0050, np.maximum(np.maximum(Y(p) - 1.715, 1.475 - Y(p)), .035 - Z(p)), .005)
def horn(p, c, s): q = (p - V(*c)) / s; return np.minimum.reduce([np.hypot(np.hypot(X(q), Y(q)) - .016, Z(q)) - .0042, cap(q, (0, -.016, 0), (.030, -.012, 0), .0042, .0105), cap(q, (0, .016, 0), (-.022, .016, 0), .0038, .0050)]) * s
def sack(p):
    q = p - V(0, 1.13, .262); d = ell(q, (0, -.03, 0), (.185, .225, .140)); d = smin(d, ell(q, (.03, -.15, .01), (.165, .125, .135)), .05) + .008 * np.sin(X(q) * 38 + 2 * np.sin(Y(q) * 13)) * np.clip(-Y(q) * 5 + .5, 0, 1); mouth = Y(q) - .145; d = smax(d, mouth, .01); return smax(d, -np.maximum(ell(q, (0, -.03, 0), (.165, .205, .120)), .02 - Y(q)), .008)
sack_rim = lambda p: (lambda q: np.hypot(np.hypot(X(q) / .118, Z(q) / .090) * .10 - .10, Y(q) - .145) - .012)(p - V(0, 1.13, .262))
LET = [(-.065, .16, .02, .3, .1), (-.02, .19, -.02, -.12, .2), (.035, .175, .03, .20, -.1), (.075, .165, -.01, -.35, .15), (.0, .165, .055, .05, -.2), (-.045, .205, -.045, .22, 0.)]
def letters(p, ink=False):
    d = far(p)
    for x, y, z, a, b in LET:
        q = p - V(x, 1.13 + y, .262 + z); c, s = np.cos(a), np.sin(a); u, v = X(q) * c + Y(q) * s, Y(q) * c - X(q) * s; w = Z(q) - b * u; sheet = np.maximum(np.maximum(np.abs(u) - .046, np.abs(v) - .066), np.abs(w) - .0045)
        d = np.minimum(d, np.maximum(np.minimum(np.hypot(u, v - .012) - .014, np.maximum(np.abs(np.abs(u) * .9 + v - .060) - .003, np.abs(u) - .046)), np.maximum(sheet - .0025, np.abs(v) - .066)) if ink else sheet)
    return d
sack_ink = lambda p: (lambda q: np.maximum(np.abs(sack(p)) - .0040, np.maximum(-Z(q), (lambda u, v: np.minimum.reduce([np.maximum(np.abs(np.hypot(u, v) - .052) - .006, u * 0), np.maximum(np.abs(np.hypot(u, v) - .036) - .003, u * 0)] + [np.maximum(np.abs(v - k + .008 * np.sin(u * 60)) - .003, np.abs(u - .095) - .045) for k in (-.03, -.01, .01, .03)]))(X(q) + .03, Y(q) + .07))))(p - V(0, 1.13, .262))
shoulder_straps = lambda p: smax(smax(layer(p, .023, .0050), np.abs(np.abs(X(p)) - .100) - .015, .003), 1.12 - Y(p), .004)
stamps = lambda p: np.minimum.reduce([box(p, (x, .945, -.158 + .4 * abs(x + .10)), (.016, .030, .014), .006) for x in (-.13, -.09)])
# ---- the crossing guard --------------------------------------------------------------
GK = (.985, .66, (.170, .146), (.228, .208))
g_skirt = lambda p: shell(p, *GK, 8, .045, .0070, .08)[0]
def g_line(p): _, e, th, t = shell(p, *GK, 8, .045, .0070, .08); return np.maximum(np.abs(e) - .0110, np.maximum(np.minimum(np.abs(Y(p) - .700), np.abs(Y(p) - .722)) - .0065, (.09 - np.abs(th)) * .15))
g_rune = lambda p: (lambda s: hem_rune(s[1], s[2], Y(p) - .752, .215))(shell(p, *GK, 8, .045, .0070, .08))
def pel_cut(p): x = np.abs(X(p)); return np.maximum(np.where(x < .17, 1.205 + .015 * np.cos(X(p) * 14) - Y(p), -9.), np.maximum(x - .245, Y(p) - 1.482 - .1 * (x > .12)))
def pelerine(p): return smax(layer(p, .030 + .012 * np.clip((np.abs(X(p)) - .12) / .12, 0, 1), .0065), np.maximum(pel_cut(p), np.where(Z(p) < 0, .006 - np.abs(X(p)), -9.)), .005)
def pel_line(p): return np.maximum(np.maximum(layer(p, .033 + .012 * np.clip((np.abs(X(p)) - .12) / .12, 0, 1), .0072), pel_cut(p) + .004), np.minimum(-.022 - pel_cut(p) + 9 * (Y(p) > 1.455) * (np.abs(X(p)) < .215), np.where(Z(p) < 0, np.abs(np.abs(X(p)) - .014) - .0045, 9.)))
def pel_clasp(p): return np.minimum.reduce([L(np.stack([X(p) - s * .030, Y(p) - 1.415, np.where(Z(p) < 0, SKIN(p) - .040, 9.)], -1)) - .013 for s in (-1, 1)] + [np.maximum(np.abs(np.hypot(X(p), (Y(p) - 1.417) * 1.6) - .028) - .004, np.maximum(np.where(Z(p) < 0, np.abs(SKIN(p) - .042) - .004, 9.), Y(p) - 1.419))])
dome = lambda p: ell(p, (0, 1.690, .004), (.134, .128, .140))
helmet = lambda p: np.minimum(smax(smax(dome(p), -(dome(p) + .012), .003), 1.690 - .22 * np.clip(Z(p), 0, 1) - Y(p), .004), smax(np.abs(Y(p) - 1.692 + .22 * np.clip(Z(p), 0, 1) + .25 * np.clip(-Z(p) - .12, 0, 1)) - .0065, np.maximum(np.hypot(X(p) * 1.10, Z(p) + .004) - .176, -dome(p) - .01), .005))
helm_line = lambda p: np.maximum(np.maximum(np.abs(dome(p)) - .0040, np.minimum(np.abs(Y(p) - 1.722 + .22 * np.clip(Z(p), 0, 1)) - .014, 9.)), 1.69 - Y(p))
crest = lambda p: np.maximum(np.maximum(dome(p) - .026 * np.clip(1.2 - np.abs(Z(p)) * 3, .3, 1), -dome(p) - .004), np.maximum(np.abs(X(p)) - .013, 1.745 - Y(p)))
lamp_ring = lambda p: (lambda q: np.maximum(np.maximum(np.abs(np.hypot(X(q), Y(q)) - .033) - .007, np.abs(Z(q)) - .020), 0 * X(q) - 9))(p - V(0, 1.768, -.122)); lamp_glass = lambda p: ell(p, (0, 1.768, -.128), (.029, .029, .020))
g_belt = lambda p: np.minimum(belt_(p, 1.0, .026), np.minimum(sash(p, 1, .024, .020), sash(p, -1, .024, .020)))
g_lantern = lambda p: (lambda q: np.minimum.reduce([np.maximum(np.hypot(X(q), Z(q)) - .040, np.abs(np.abs(Y(q)) - .052) - .009), np.maximum(np.hypot(X(q), Z(q)) - .022, np.abs(Y(q) - .072) - .014), np.hypot(np.hypot(X(q), Y(q) - .100) - .022, Z(q)) - .0045] + [cap(q, (.034 * np.sin(a), -.05, .034 * np.cos(a)), (.034 * np.sin(a), .05, .034 * np.cos(a)), .004, .004) for a in (0, 1.57, 3.14, 4.71)]))(p - V(-.238, .860, -.03)); g_fire = lambda p: ell(p, (-.238, .860, -.03), (.029, .044, .029))
whistle = lambda p: np.minimum(np.maximum(np.hypot(Y(p) - 1.330, Z(p) + .190) - .017, np.abs(X(p) - .012) - .012), box(p, (.012, 1.342, -.212), (.010, .007, .022), .003))

# ---- what they fight with. Measured on Rook's hand, like weapons.py ---------------------
HY = 1.512; w = lambda p: (X(p) - BX, Y(p) - HY, Z(p))
def punch(p):                                 # a ticket punch as long as an arm
    x, y, z = w(p); q = np.stack([x, y, z], -1); d = cap(q, (0, 0, .17), (0, 0, -.48), .0165, .018); d = np.minimum(d, L(q - V(0, 0, .175)) - .024)
    for a, b in zip([(.145, 0, -.02), (.135, 0, -.18), (.085, 0, -.36)], [(.135, 0, -.18), (.085, 0, -.36), (.02, 0, -.50)]): d = np.minimum(d, cap(q, a, b, .0135, .0150))
    d = np.minimum(d, L(q - V(.147, 0, -.01)) - .020); return d
def punch_head(p):
    x, y, z = w(p); q = np.stack([x, y, z], -1); d = np.maximum(np.hypot(x - .015, z + .50) - .050, np.abs(y) - .030); lo = box(q, (-.050, 0, -.70), (.026, .036, .190), .016); lo = np.minimum(lo, cap(q, (0, 0, -.50), (-.045, 0, -.58), .030, .030)); up = np.minimum(box(q, (.095, 0, -.72), (.024, .032, .170), .016), cap(q, (.02, 0, -.50), (.090, 0, -.60), .028, .028))
    return np.minimum.reduce([d, np.maximum(lo, -np.maximum(np.hypot(y, z + .82) - .020, np.abs(x + .05) - .1)), up, np.maximum(np.hypot(y, z + .82) - .034, np.abs(x - .118) - .022)])
def punch_brass(p): x, y, z = w(p); return np.minimum.reduce([np.maximum(np.hypot(x - .015, z + .50) - .026, np.abs(y) - .037), np.maximum(np.hypot(y, z + .82) - .017, np.abs(x - .035) - .042), np.maximum(np.maximum(np.abs(z + .66) - .012, np.abs(y) - .0385), np.minimum(np.abs(x + .05) - .029, np.abs(x - .095) - .027)), np.hypot(np.hypot(x - .036, z + .56) - .016, y) - .005])
def stamp_wood(p):
    x, y, z = w(p); q = np.stack([x, y, z], -1); d = cap(q, (0, 0, .24), (0, 0, -.74), .0165, .0185) - .0015 * np.sin(z * 200); r = np.hypot(y, z + .80); a = np.interp(x, [-.19, -.17, -.13, -.09, -.04, .04, .07, .09], [.02, .045, .050, .034, .062, .080, .110, .112]).astype(np.float32); return np.minimum(d, smax(r - a, np.abs(x + .05) - .14, .008))
stamp_iron = lambda p: (lambda x, y, z: np.minimum(np.maximum(np.hypot(y, z + .80) - .124, np.abs(x - .105) - .018), np.maximum(np.maximum(np.hypot(y, z + .80) - .072, .055 - np.hypot(y, z + .80)), np.abs(x + .012) - .010)))(*w(p))
def stamp_ink(p):                             # the postmark, in relief
    x, y, z = w(p); r = np.hypot(y, z + .80); a = np.arctan2(y, z + .80); star = r - .034 - .014 * np.cos(a * 5); return np.maximum(np.minimum.reduce([np.abs(r - .110) - .010, np.abs(r - .072) - .005, star, np.maximum(np.abs(((a / (np.pi / 8)) % 1 - .5) * np.pi / 8 * r) - .006, np.abs(r - .091) - .008)]), np.abs(x - .128) - .014)
SZ = -.98
def sign_pole(p): x, y, z = w(p); return np.minimum(cap(np.stack([x, y, z], -1), (0, 0, .42), (0, 0, SZ + .1), .0170, .0165), L(np.stack([x, y, z - .43], -1)) - .026)
def sign_stripe(p): x, y, z = w(p); return np.maximum(np.hypot(x, y) - .0195, np.maximum(np.abs(((z + .5 * x) / .17) % 1 - .5) * .17 - .042, np.maximum(z + .12, SZ + .16 - z)))
def sign_disc(p): x, y, z = w(p); r = np.hypot(x, z - SZ); a = np.arctan2(x, z - SZ); e = r - .205 / np.cos((a + np.pi / 8) % (np.pi / 4) - np.pi / 8); e = np.maximum(e, -(np.hypot(x - .15, z - SZ + .19) - .035)); return np.maximum(e * .92, np.abs(y) - np.clip(-e * .35, .002, .0095))
def sign_ink(p): x, y, z = w(p); r = np.hypot(x, z - SZ); a = np.arctan2(x, z - SZ); e = r - .205 / np.cos((a + np.pi / 8) % (np.pi / 4) - np.pi / 8); return np.maximum(np.minimum(np.abs(e + .030) - .0065, np.maximum(np.abs(x) - .125, np.abs(z - SZ) - .030)), np.abs(y) - .0125)
def sign_iron(p): x, y, z = w(p); return np.minimum.reduce([box(np.stack([x, y, z], -1), (0, 0, SZ + .20), (.032, .026, .020), .006), box(np.stack([x, y, z], -1), (0, 0, SZ + .13), (.026, .022, .040), .006), box(np.stack([x, y, z], -1), (0, 0, -.155), (.030, .030, .012), .005)])

HEAD = ("strands", "mask", "mask_trim", "mask_slots", "pod", "pod_gem", "cap", "cap_band", "visor", "badge", "flap", "helmet", "helm_line", "crest", "lamp_ring", "lamp_glass"); HATS = HEAD[6:]; LEGS = ("skirt", "skirt_line", "skirt_patch", "skirt_stitch", "skirt_rune"); HIPS = ("satchel", "clips", "tape", "changer", "stamps", "lantern", "fire"); CHEST = ("sack", "sack_rim", "letters", "letters_ink", "sack_ink", "whistle", "collar", "collar_line", "hose_box", "tank", "clock", "clock_rim", "clock_ink")
MORE = ["L_Hand", "R_Hand", "C_Neck", "C_Spine", "C_Chest", "L_Shoulder", "R_Shoulder"]
def bones(j):
    up = {c: i for i, x in enumerate(j["nodes"]) for c in x.get("children", [])}; at = {}
    for i, x in enumerate(j["nodes"]):
        t, k = np.zeros(3), i
        while k is not None: t += j["nodes"][k].get("translation", [0, 0, 0]); k = up.get(k)
        at[x.get("name")] = t
    B = skeleton(j); n = [b[0] for b in B]; parent = {"L_Hand": 9, "R_Hand": 10}; return B + [("J_Bip_" + m, parent.get(m, 0), tuple(at["J_Bip_" + m])) for m in MORE]
def weigher(B, body):
    hip, knee = B[0][2][1], B[5][2][1]; torso = body.only(body.weight("Hand", "Neck", "Head", "Leg", "Foot") < .3)
    def weights(part, v):
        W = np.zeros((len(v), len(B)), np.float32); x, y, z = v.T; r = np.clip(.5 + x / .10, 0, 1)
        if part in HEAD: W[:, 2] = 1
        elif part in LEGS: t = np.clip((hip - y) / (hip - knee), 0, 1) * .55; W[:, 0] = 1 - t; W[:, 3] = t * (1 - r); W[:, 4] = t * r
        elif part in HIPS: W[:, 0] = 1
        elif part in CHEST: W[:, 1] = 1
        elif part == "hose": W[:, 2] = np.clip((y - 1.34) / .17, 0, 1); W[:, 1] = 1 - W[:, 2]
        elif part.startswith(("boot_", "shin_")): W[:, 5 if part[-1] == "l" else 6] = 1
        else: W = torso.follow(v, B, 60)
        return four(W)
    return weights

HAIR = {"conductor": ("Sendagaya_Shino", "_02", (1.05, 1.04, 1.06), (0, .012, -.004)), "postman": ("Vita", "_03", (1.06, 1.04, 1.04), (0, .006, -.006)), "guard": ("Sakurada_Fumiriya", "_02", (1.04, 1.03, 1.04), (0, .004, -.004))}
RAISE = {"guard": .020}                       # how much higher the hat sits, so that the fringe shows
def under_hat(m, who):                        # hair pressed flat where the hat covers it
    v = m[0].copy(); brim = 1.708 + RAISE.get(who, 0) - .10 * v[:, 2]; r = np.hypot(v[:, 0], v[:, 2]); most = np.interp(v[:, 1] - brim, [-.030, -.004, .02, .06, .09], [.30, .114, .108, .092, .060]); k = np.minimum(1, most / np.maximum(r, 1e-6)); v[:, 0] *= k; v[:, 2] *= k; v[:, 1] = np.minimum(v[:, 1], brim + .085); return (v.astype(np.float32), *m[1:])
def main(folder, names):
    global SKIN, FACE; from raiders import hair; import hero; F_ = __import__('pathlib').Path(folder)
    j, blob, _ = read_vrm(OUT / "hero_body.glb"); B = bones(j); body = Body(OUT / "hero_body.glb"); wt = weigher(B, body)
    dressed = body.only((body.p[:, 1] > .84) & (body.weight("Hand", "Neck", "Head", "Thumb", "Index", "Middle", "Ring", "Little") < .6)); SKIN = dressed.skin((-.64, .86, -.22), (.64, 1.52, .22), fill=.05, h=.0075, soft=2.2); files = []; write = lambda *a: files.append(a)
    face = Body(OUT / "hero_body.glb", ("HAIR", "Eye", "FaceMouth", "FaceBrow", "CLOTH", "AccessoryNeck")); FACE = face.only((np.abs(face.p[:, 0]) < .095) & (face.p[:, 1] > 1.50) & (face.p[:, 2] < .05)).skin((-.12, 1.50, -.17), (.12, 1.66, .06), fill=.03, h=.0035, soft=2.4); hero.BODY = body; hero.fit(body, people.boot); head = V(*B[2][2])
    strands = lambda who: note(lambda: under_hat(hair(F_ / f"{HAIR[who][0]}.vrm", head, HAIR[who][1])(*HAIR[who][2:]), who)); plates = lambda side=-1, out=0.: {"plate": mesh(lambda p: pauldron(p, side, out), *S_, .0040), "plate_rim": mesh(lambda p: pauldron_rim(p, side, out), *S_, .0032), "gem": mesh(lambda p: gem(p, side, out), *S_, .0030), "gem_ring": mesh(lambda p: gem_ring(p, side, out), *S_, .0026)}
    T = ((-.26, .88, -.24), (.26, 1.53, .22)); arms = [((-.62, 1.30, -.12), (-.24, 1.50, .12)), ((.24, 1.30, -.12), (.62, 1.50, .12))]; A = ((-.62, .88, -.24), (.62, 1.53, .22)); H = ((-.14, 1.43, -.17), (.14, 1.78, .14)); F = ((-.13, 1.48, -.19), (.13, 1.64, .05)); S_ = ((-.36, 1.33, -.16), (.36, 1.58, .16)); C = ((-.19, 1.62, -.24), (.19, 1.86, .19)); K = ((-.31, .24, -.31), (.31, 1.0, .30)); up = lambda f, h=.0040: mesh(f, *T, h)
    base = {"mask": mesh(mask, *F, .0028, .4), "mask_trim": mesh(mask_trim, *F, .0024, .4), "mask_slots": mesh(mask_slots, *F, .0020, .5), "bracer": split(bracer, arms, .0042), "bracer_rim": split(bracer_rim, arms, .0036), "bracer_rune": split(bracer_rune, arms, .0030), "jacket": mesh(jacket, *A, .0058, .25), "collar": mesh(collar, (-.12, 1.42, -.12), (.12, 1.53, .12), .0040), "cuffs": split(cuffs, arms, .0045), "cuff_line": split(cuff_line, arms, .0038), "boot_r": mesh(people.boot, (-.06, .06, -.08), (.17, .44, .17), .0060), "boot_l": mesh(lambda p: people.boot(p * V(-1, 1, 1)), (-.17, .06, -.08), (.06, .44, .17), .0060)} | both("shin", hero.greave, (-.05, .14, -.13), (.17, .52, .03), .0045)
    badge = lambda x, y, out: {k: mesh(lambda p, k=k: clock(p, x, y, out, k), (x - .05, y - .05, -.26), (x + .05, y + .05, -.02), .0026, .5) for k in ("clock", "clock_rim", "clock_ink")}
    tins = lambda t: {"pod": mesh(filters(t), *F, .0026, .4), "pod_gem": mesh(holes(t), *F, .0026, .5)}
    if "conductor" in names:
        write(OUT / "conductor_gear.glb", "Gear", base | tins(PODS) | plates() | badge(.118, 1.375, .028) | {"strands": strands("conductor"), "skirt_rune": mesh(coat_rune, *K, .0046), "collar": mesh(lambda p: high_collar(p + V(0, .030, 0)), (-.15, 1.42, -.15), (.15, 1.60, .16), .0040), "collar_line": mesh(lambda p: collar_line(p + V(0, .030, 0)), (-.15, 1.42, -.15), (.15, 1.60, .16), .0032), "cap": mesh(c_cap, *C, .0050), "cap_band": mesh(c_band, *C, .0040), "visor": mesh(visor, *C, .0040), "badge": mesh(lambda p: wheel_badge(p, (0, 1.752, -.136), .029), (-.08, 1.70, -.17), (.08, 1.80, -.10), .0026, .5),
            "flapfront": up(flap), "flap_line": up(flap_line, .0036), "buttons": up(lambda p: dots(p, C_BUTTONS, .0135, .026), .0036), "skirt": mesh(torn(coat, around, .315, .2), *K, .0060), "skirt_line": mesh(torn(coat_line, around, .315, .2), *K, .0052), "skirt_patch": mesh(coat_patch, *K, .0055), "skirt_stitch": mesh(coat_stitch, *K, .0042), "belt": up(belt_), "buckle": up(buckle_, .0035), "strap": up(lambda p: sash(p, 1)),
            "satchel": mesh(satchel, (.18, .70, -.13), (.31, .90, .10), .005), "clips": mesh(satchel_clip, (.26, .77, -.08), (.30, .83, .05), .003), "tape": mesh(tape, (.18, .23, -.20), (.28, .89, -.06), .0034), "changer": mesh(changer, (-.14, .92, -.20), (-.02, 1.04, -.13), .0032)}, B, wt)
    if "postman" in names:
        S = ((-.21, .82, .10), (.21, 1.42, .43))
        write(OUT / "postman_gear.glb", "Gear", base | tins(PODS) | plates() | badge(.100, 1.335, .032) | {"strands": strands("postman"), "skirt_rune": mesh(p_rune, (-.24, .78, -.22), (.24, 1.0, .20), .0040), "cap": mesh(kepi, *C, .0050), "cap_band": mesh(kepi_band, *C, .0040), "visor": mesh(lambda p: visor(p, .142), *C, .0040), "flap": mesh(neck_flap, (-.20, 1.46, .02), (.20, 1.73, .20), .0050), "badge": mesh(lambda p: horn(p, (0, 1.768, -.126), 1.15), (-.06, 1.73, -.16), (.06, 1.81, -.09), .0026, .5),
            "flap_line": up(p_line2, .0036), "buttons": up(lambda p: dots(p, P_BUTTONS, .0115, .021), .0036), "skirt": mesh(torn(p_skirt, around, .802, .6), (-.24, .78, -.22), (.24, 1.0, .20), .0060), "skirt_line": mesh(torn(p_line, around, .802, .6), (-.24, .78, -.22), (.24, 1.0, .20), .0045), "belt": up(belt_), "buckle": up(buckle_, .0035), "strap": up(shoulder_straps),
            "sack": mesh(sack, *S, .0070), "sack_rim": mesh(sack_rim, *S, .0055), "sack_ink": mesh(sack_ink, *S, .0045), "letters": mesh(letters, *S, .0045), "letters_ink": mesh(lambda p: letters(p, True), *S, .0032), "stamps": mesh(stamps, (-.16, .90, -.20), (-.06, .99, -.11), .0035)}, B, wt)
    if "guard" in names:
        write(OUT / "guard_gear.glb", "Gear", base | tins(PODS) | plates(-1, .012) | badge(-.110, 1.335, .044) | {"strands": strands("guard"), "skirt_rune": mesh(g_rune, (-.26, .64, -.25), (.26, 1.0, .23), .0044), "tank": mesh(tank, (.06, 1.23, -.22), (.14, 1.33, -.15), .0036), "hose": mesh(hose, (-.04, 1.28, -.27), (.14, 1.57, -.13), .0036), "hose_box": mesh(hose_box, (.04, 1.22, -.22), (.16, 1.35, -.13), .0036), "helmet": mesh(helmet, *C, .0045), "helm_line": mesh(helm_line, *C, .0036), "crest": mesh(crest, *C, .0045), "lamp_ring": mesh(lamp_ring, (-.05, 1.72, -.16), (.05, 1.82, -.08), .0032), "lamp_glass": mesh(lamp_glass, (-.05, 1.72, -.16), (.05, 1.82, -.08), .0040),
            "buttons": up(lambda p: dots(p, P_BUTTONS[:3], .0125, .021), .0036), "skirt": mesh(torn(g_skirt, around, .662, .9), (-.26, .64, -.25), (.26, 1.0, .23), .0065), "skirt_line": mesh(torn(g_line, around, .662, .9), (-.26, .64, -.25), (.26, 1.0, .23), .0048), "belt": up(g_belt), "buckle": up(buckle_, .0035), "pelerine": mesh(pelerine, (-.34, 1.17, -.24), (.34, 1.51, .24), .0055), "pel_line": mesh(pel_line, (-.34, 1.17, -.24), (.34, 1.51, .24), .0042), "pel_clasp": mesh(pel_clasp, (-.06, 1.37, -.22), (.06, 1.45, -.04), .0032),
            "lantern": mesh(g_lantern, (-.29, .79, -.08), (-.19, .99, .02), .0036), "fire": mesh(g_fire, (-.28, .80, -.07), (-.20, .92, .01), .0045)}, B, wt)
    if "tools" in names:
        from wardrobe import WEAR, wear
        M = ((.55, 1.45, -.93), (.87, 1.575, .22)); N = ((.47, 1.37, -.95), (.85, 1.655, .29)); O = ((.46, 1.46, -1.22), (.92, 1.56, .47))
        write(OUT / "soldier_tools.glb", "Tools", {"punch": mesh(punch, *M, .0042), "punch_head": mesh(punch_head, *M, .0042), "punch_brass": mesh(punch_brass, *M, .0032), "stamp": mesh(stamp_wood, *N, .0048), "stamp_iron": mesh(stamp_iron, *N, .0046), "stamp_ink": mesh(stamp_ink, (.78, 1.37, -.95), (.85, 1.655, -.65), .0036), "sign": mesh(sign_disc, *O, .0036), "sign_ink": mesh(sign_ink, *O, .0036), "sign_pole": mesh(sign_pole, *O, .0045), "sign_stripe": mesh(sign_stripe, *O, .0038), "sign_iron": mesh(sign_iron, *O, .0040)}, WEAR, wear)
    import multiprocessing as mp
    with mp.get_context("fork").Pool(4) as pool: done = pool.map(run, range(len(JOBS)), 1)
    for path, name, parts, rig, how in files:
        empty = [k for k, i in parts.items() if not len(done[i][2])]; assert not empty, empty
        write_glb(path, name, {k: (done[i][0] + V(0, RAISE.get(path.name.split('_')[0], 0), 0), *done[i][1:]) if k in HATS else done[i] for k, i in parts.items()}, rig, how)
    if "guard" in names:                       # the other two wear hair whose picture the raiders already have
        read_vrm(F_ / "Sakurada_Fumiriya.vrm")[2]["F00_000_Hair_00_01"].convert("RGBA").save(OUT / "guard_hair.png")
if __name__ == "__main__": main(sys.argv[1], sys.argv[2:] or ["conductor", "postman", "guard", "tools"])
